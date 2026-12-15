# Starting from an Image of php
FROM php:8.2-apache

# Installation of the dependencies of Omeka S:
RUN apt-get update
RUN apt-get install -y unzip imagemagick libicu-dev
RUN docker-php-ext-install pdo_mysql intl
RUN a2enmod rewrite

# Donwloading Omeka S and the modules (Foundation, Faceted Browse and CSS Editor)
ADD https://github.com/omeka/omeka-s/releases/download/v4.2.1/omeka-s-4.2.1.zip /tmp/omeka.zip
ADD https://github.com/omeka-s-modules/FacetedBrowse/releases/download/v1.10.1/FacetedBrowse-1.10.1.zip /tmp/faceted_browse.zip
ADD https://github.com/omeka-s-themes/foundation-s/releases/download/v1.5.4/foundation-1.5.4.zip /tmp/foundation.zip
ADD https://github.com/omeka-s-modules/CSSEditor/releases/download/v1.3.1/CSSEditor-1.3.1.zip /tmp/css_editor.zip

# Unziping the files
RUN unzip -q /tmp/omeka.zip -d /tmp && cp -a /tmp/omeka-s/. /var/www/html/
RUN unzip -q /tmp/faceted_browse.zip -d /var/www/html/modules
RUN unzip -q /tmp/css_editor.zip -d /var/www/html/modules
RUN unzip -q /tmp/foundation.zip -d /var/www/html/themes

# Modifiying the permissions
RUN chown -R www-data:www-data /var/www/html/files

# Connexion to the database
COPY database.ini /var/www/html/config/database.ini

# Modifying the color of the theme foundation
RUN sed -i -e 's/#fc0\b/#a67c00/g' \
    -e 's/hsl(48,100%,4[23]\(\.5\)\?%)/#7a5b00/g' \
    -e 's/hsl(48,100%,47.5%)/#8f6b00/g' \
    -e 's/rgba(255,204,0,.5)/rgba(166,124,0,.5)/g' \
    /var/www/html/themes/foundation/asset/css/inkwell.css

# Our changes to the theme templates (no small search box, Log in / Log out button)
COPY theme/ /var/www/html/themes/foundation/view/

# Adding the banner image to the files folder
COPY --chown=www-data:www-data assets/banner.jpg /var/www/html/files/asset/5d25518e2f6881956ac572813c84bb9d93f8ce4c.jpg
