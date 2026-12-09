# Image of our Omeka S site. Docker builds it with: docker compose up -d --build

# 1. Start from an image that already has PHP and the Apache web server
FROM php:8.2-apache

# 2. Install what Omeka needs:
#    unzip to open the zip files, imagemagick to make the thumbnails,
#    the PHP extensions pdo_mysql (database) and intl (languages),
#    and the Apache "rewrite" module for the nice URLs of Omeka
RUN apt-get update
RUN apt-get install -y unzip imagemagick libicu-dev
RUN docker-php-ext-install pdo_mysql intl
RUN a2enmod rewrite

# 3. Download Omeka S, the Faceted Browse module (Search page) and the Foundation theme
ADD https://github.com/omeka/omeka-s/releases/download/v4.2.1/omeka-s-4.2.1.zip /tmp/omeka.zip
ADD https://github.com/omeka-s-modules/FacetedBrowse/releases/download/v1.10.1/FacetedBrowse-1.10.1.zip /tmp/faceted_browse.zip
ADD https://github.com/omeka-s-themes/foundation-s/releases/download/v1.5.4/foundation-1.5.4.zip /tmp/foundation.zip

# 4. Unzip them in the folder of the web server
RUN unzip -q /tmp/omeka.zip -d /tmp && cp -a /tmp/omeka-s/. /var/www/html/
RUN unzip -q /tmp/faceted_browse.zip -d /var/www/html/modules
RUN unzip -q /tmp/foundation.zip -d /var/www/html/themes

# 5. Let Apache (user www-data) write the uploaded files
RUN chown -R www-data:www-data /var/www/html/files

# 6. Tell Omeka how to connect to the database
COPY database.ini /var/www/html/config/database.ini

# 7. Use a darker yellow in the "Inkwell" style of the theme (the original is too light)
RUN sed -i -e 's/#fc0\b/#a67c00/g' \
    -e 's/hsl(48,100%,4[23]\(\.5\)\?%)/#7a5b00/g' \
    -e 's/hsl(48,100%,47.5%)/#8f6b00/g' \
    -e 's/rgba(255,204,0,.5)/rgba(166,124,0,.5)/g' \
    /var/www/html/themes/foundation/asset/css/inkwell.css

# 8. Add the banner of the home page, with the file name Omeka saved in the database
COPY --chown=www-data:www-data assets/banner.jpg /var/www/html/files/asset/5d25518e2f6881956ac572813c84bb9d93f8ce4c.jpg
