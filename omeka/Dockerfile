FROM php:8.2-apache

# ImageMagick makes the thumbnails, intl and pdo_mysql are needed by Omeka S
RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip imagemagick libicu-dev \
    && docker-php-ext-install pdo_mysql intl \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

ARG OMEKA_VERSION=4.2.1
ARG FACETED_BROWSE_VERSION=1.10.1
ARG FOUNDATION_VERSION=1.5.4

# Omeka S, the Faceted Browse module and the Foundation theme
ADD https://github.com/omeka/omeka-s/releases/download/v${OMEKA_VERSION}/omeka-s-${OMEKA_VERSION}.zip /tmp/omeka.zip
ADD https://github.com/omeka-s-modules/FacetedBrowse/releases/download/v${FACETED_BROWSE_VERSION}/FacetedBrowse-${FACETED_BROWSE_VERSION}.zip /tmp/faceted_browse.zip
ADD https://github.com/omeka-s-themes/foundation-s/releases/download/v${FOUNDATION_VERSION}/foundation-${FOUNDATION_VERSION}.zip /tmp/foundation.zip

RUN unzip -q /tmp/omeka.zip -d /tmp \
    && cp -a /tmp/omeka-s/. /var/www/html/ \
    && unzip -q /tmp/faceted_browse.zip -d /var/www/html/modules \
    && unzip -q /tmp/foundation.zip -d /var/www/html/themes \
    && rm -rf /tmp/omeka.zip /tmp/omeka-s /tmp/faceted_browse.zip /tmp/foundation.zip \
    && chown -R www-data:www-data /var/www/html/files

COPY database.ini /var/www/html/config/database.ini

# Darker yellow for the links of the Inkwell style (the original #fc0 is hard to read)
RUN sed -i 's/#fc0\b/#a67c00/g; s/hsl(48,100%,43%)/#7a5b00/g' \
    /var/www/html/themes/foundation/asset/css/inkwell.css

# Banner of the home page. The file name is the one Omeka gave it (table "asset")
COPY --chown=www-data:www-data assets/banner.jpg /var/www/html/files/asset/5d25518e2f6881956ac572813c84bb9d93f8ce4c.jpg
