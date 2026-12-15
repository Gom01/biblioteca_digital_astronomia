# Biblioteca Digital de Astronomía

The goal of this project is to make a free digital library about astronomy. It puts together three
NASA sources:

| Resource | Source |
|---|---|
| Images | [APOD (Astronomy Picture of the Day)](https://apod.nasa.gov/apod/archivepix.html) |
| Articles | [NASA Science](https://science.nasa.gov) |
| Videos | [NASA on YouTube](https://www.youtube.com/@NASA) |

Every resource is described with Dublin Core, keeps a link to its original page and has
subjects from the [Unified Astronomy Thesaurus (UAT)](https://astrothesaurus.org).

We don't add the resources by hand: a Python program (an ETL) does it for us.

## Diagram

```mermaid
flowchart LR
    A["APOD"] --> E
    N["NASA Science"] --> E
    Y["YouTube"] --> E
    E["Extract"] --> R[("data/raw")]
    R --> T1["Transform 1<br/>filter and clean"] --> I[("data/intermediate")]
    I --> T2["Transform 2<br/>common format and UAT"] --> F[("data/final")]
    F --> L["Load"] --> O[("Omeka S")]
```

## ETL workflow

1. **Extract**: we download the data of each source and save it without changing it in
   `data/raw/`.
2. **Transform Intermediate**: we remove what we don't want (videos in APOD, Earth articles in
   NASA Science, live streams on YouTube...) and clean the text. Result in
   `data/intermediate/`.
3. **Transform Final**: we put the three sources in the same format and look for UAT terms
   in the title and the text to get the subjects. When a subject is a broader term of
   another one ("Solar system" + "Neptune"), only the specific one is kept. Each resource
   also gets its thematic categories (see below). Result in `data/final/`.
4. **Load**: we send the final files to Omeka with its API. Only the new resources are
   added; for the resources already in Omeka, only their categories are updated.
   Images are copied into Omeka, videos stay on YouTube. At the end, the subject list
   and the category filter of the Search page are updated.

### Thematic categories

`CATEGORIES` in `src/transform/uat.py` is a closed list of 14 broad UAT terms ("The Sun",
"Solar system planets", "Cosmology"...). A resource is in a category if one of its subjects
is the category or a narrower term of it (the category "The Sun" also takes the terms
under "Solar physics"). A resource can be in several categories.

Each category is an Omeka item set, with its UAT label in `dcterms:title` and its UAT URI
in `dcterms:subject`. The ETL creates the missing item sets, puts each item in the item
sets of its categories, and adds the "Category (UAT)" filter to the Search page. The
subjects that are also categories stay in `dcterms:subject`.

Each item also links to its category item sets in `dcterms:isPartOf`. The "Category (UAT)"
filter uses these values and not the item sets: Omeka joins item sets with OR, but the
values of the Search page are joined with AND, so choosing "The Sun" and "Solar system
planets" shows only the resources that are in both categories (and the "Collection" filter
still narrows the results).

A source has the same file name at every step (`data/raw/youtube.json`,
`data/intermediate/youtube.json`, `data/final/youtube.json`). The three sources end in
the same format, so we only need one Load.

```
src/
├── main.py         # runs the whole ETL (all the file paths are here)
├── utils.py        # read and write JSON files
├── extract/        # one file per source
├── transform/      # one file per source + uat.py (subjects and categories)
└── load/omeka.py   # sends the items to Omeka
data/
├── raw/
├── intermediate/
├── final/
└── uat/
    ├── UAT_list.json        # the UAT thesaurus (v6.0.0)
    └── UAT_deprecated.json  # deprecated UAT terms -> term to use instead
scripts/
├── check_uat.py             # checks the subjects of data/final (run by main.py)
└── build_uat_deprecated.py  # makes UAT_deprecated.json (only for a new UAT version)
omeka/
├── Dockerfile      # Omeka S 4.2.1 + Faceted Browse module + Foundation theme
├── database.ini    # database connection of Omeka
├── db/init.sql     # Omeka configuration (site, pages, templates...)
└── assets/         # banner of the home page
docker-compose.yml  # starts Omeka and its MariaDB database
```

## Tools

- Python 3.14 with [uv](https://docs.astral.sh/uv/)
- requests (APIs), beautifulsoup4 (HTML), python-dotenv (API keys)
- Omeka S 4.2.1 and MariaDB with Docker
- Ruff and mypy to check the code
- Claude Code to help for documentation and creations of functions

## Requirements

- [uv](https://docs.astral.sh/uv/getting-started/installation/)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- A YouTube Data API v3 key (optional: without it, we use the videos already in
  `data/raw/youtube.json`)

## Installation guide

1. Start Omeka:

   ```bash
   docker compose up -d --build
   ```

   The first time, the database is created from `omeka/db/init.sql`, so the site is
   already configured. The site is at `http://localhost:8080` and the admin at
   `http://localhost:8080/admin`.

2. Ask for the API keys and ID.

3. Install the Python packages:

   ```bash
   uv sync
   ```

4. Copy `EXAMPLE.env` to `.env` and write your keys in it:

   ```
   YT_API_KEY=<Data API v3 key from youtube>
   OMEKA_API_URL=http://localhost:8080/api
   OMEKA_API_ID=<Ask one of the contributor>
   OMEKA_API_KEY=<Ask one of the contributor>
   ```

5. Run the ETL from the project folder:

   ```bash
   uv run src/main.py
   ```

With this command you will add the new videos on the website. To remove a resource, delete it in the
Omeka admin.

Before loading into Omeka, the ETL checks the UAT subjects of `data/final` (exact UAT
label, URI, no deprecated term, same label in the three sources). If there are errors, it
stops and nothing is loaded; warnings are only printed. You can also run the check alone:

```bash
uv run scripts/check_uat.py
```

If `data/uat/UAT_list.json` is updated to a new UAT version, change `UAT_VERSION` in
`scripts/build_uat_deprecated.py` and run it to make `UAT_deprecated.json` again.

## Changing the configuration of omeka

The configuration (users, site, pages, theme, CSS, templates, Search page...) is saved in the
database, not in the code. All the modifications should be done directly in the UI of Omeka.
If you change it, export it so the team gets it too (Omeka must be running):

```bash
bash scripts/export_omeka_config.sh
```

The script copies the database, removes from the copy what the ETL makes (items, media and
their values, the category item sets and the "Category (UAT)" filter), and writes the rest
to `omeka/db/init.sql`. So you can export at any moment, even with items in Omeka.

`init.sql` is only read when the database is empty. To start from zero with the exported
configuration, then load the resources again:

```bash
docker compose down -v
docker compose up -d --build
uv run src/main.py
```

Warnings:

- `init.sql` has the users (with their password hash) and the API keys of the team.
- `down -v` deletes everything that is not in `init.sql`: export first if you changed the
  configuration.

## Check the code

Before each commit:

```bash
uv run ruff format .
uv run ruff check .
uv run mypy src
```
