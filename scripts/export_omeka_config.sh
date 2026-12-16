#!/usr/bin/env bash
# Export the Omeka configuration to omeka/db/init.sql, without the data of the ETL.
#
# Kept: users, API keys, site, pages, theme, CSS, templates, the 3 item sets of the sources,
# Search page and its filters, vocabularies, modules, settings.
# Removed: items, media, their values, the category item sets (made by the ETL), the
# "Category (UAT)" filter (made by the ETL), sessions, jobs and the links to create a
# password (a new user must get a password in the admin, not by the link).
#
# It works on a copy of the database (omeka_export), so Omeka is not changed.
# Run it from anywhere, with Omeka running (docker compose up -d):
#
#     bash scripts/export_omeka_config.sh

set -euo pipefail
cd "$(dirname "$0")/.."

DB=(docker compose exec -T db)
ROOT=(-u root -proot)

echo "Copying the database to omeka_export..."
"${DB[@]}" mariadb "${ROOT[@]}" -e "DROP DATABASE IF EXISTS omeka_export; CREATE DATABASE omeka_export;"
"${DB[@]}" sh -c 'mariadb-dump --no-tablespaces -u root -proot omeka | mariadb -u root -proot omeka_export'

echo "Removing the data of the ETL from the copy..."
"${DB[@]}" mariadb "${ROOT[@]}" omeka_export <<'SQL'
-- Resources to remove: items, media, and the category item sets (their dcterms:subject,
-- property 3, is a UAT URI). The 3 item sets of the sources have no dcterms:subject.
CREATE TEMPORARY TABLE to_remove (id INT UNSIGNED PRIMARY KEY);
INSERT INTO to_remove
    SELECT id FROM resource
    WHERE resource_type IN ('Omeka\\Entity\\Item', 'Omeka\\Entity\\Media');
INSERT IGNORE INTO to_remove
    SELECT r.id FROM resource r JOIN value v ON v.resource_id = r.id
    WHERE r.resource_type = 'Omeka\\Entity\\ItemSet'
      AND v.property_id = 3 AND v.uri LIKE 'http://astrothesaurus.org/uat/%';

-- value.resource_id and media.item_id have no ON DELETE CASCADE: values first, then media
DELETE FROM value WHERE resource_id IN (SELECT id FROM to_remove);
DELETE FROM resource WHERE resource_type = 'Omeka\\Entity\\Media';
-- item, item_set, item_item_set, item_site and site_item_set rows go with ON DELETE CASCADE
DELETE FROM resource WHERE id IN (SELECT id FROM to_remove);

DELETE FROM fulltext_search
WHERE resource IN ('items', 'media')
   OR (resource = 'item_sets' AND id IN (SELECT id FROM to_remove));
DELETE FROM faceted_browse_facet WHERE name = 'Category (UAT)';
DELETE FROM session;
DELETE FROM job;
-- Links to create a password ("/create-password/<id>"): they must not be in the repository
DELETE FROM password_creation;
SQL

echo "Writing omeka/db/init.sql..."
# The AUTO_INCREMENT counters are removed, so that new ids start after the last kept row
"${DB[@]}" mariadb-dump --no-tablespaces "${ROOT[@]}" omeka_export \
    | sed -E 's/ AUTO_INCREMENT=[0-9]+//' > omeka/db/init.sql
"${DB[@]}" mariadb "${ROOT[@]}" -e "DROP DATABASE omeka_export;"

echo "Done. Check the changes with: git diff --stat omeka/db/init.sql"
