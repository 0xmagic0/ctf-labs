FROM php:8.3-apache

LABEL maintainer="phithon <root@leavesongs.com>"

RUN apt-get update \
    && apt-get install -y --no-install-recommends libjpeg62-turbo-dev libpng-dev libfreetype6-dev libonig-dev libicu-dev libzip-dev \
    && docker-php-ext-install bcmath gd mbstring pdo_mysql intl zip \
    && curl -#sSL -o /usr/local/bin/composer https://getcomposer.org/download/2.9.3/composer.phar \
    && chmod +x /usr/local/bin/composer \
    && rm -rf /var/lib/apt/lists/*

RUN set -ex \
    && curl -#sSL https://github.com/craftcms/craft/archive/refs/tags/5.4.0.tar.gz | tar xz --strip-components=1 -C /var/www/html \
    && cd /var/www/html \
    && sed -i 's|"craftcms/cms": "^5.0.0"|"craftcms/cms": "5.6.16"|g' composer.json \
    && sed -i 's|"craftcms/cms": "^5.0.0"|"craftcms/cms": "5.6.16"|g' composer.json.default \
    && composer config audit.block-insecure false \
    && composer install --no-scripts \
    && mv .env.example.dev .env \
    && rm composer.json \
    && mv composer.json.default composer.json \
    && composer dump-autoload -o \
    && CRAFT_ALLOW_SUPERUSER=1 php craft setup --interactive 0 \
    && sed -i 's|CRAFT_DB_SERVER=127.0.0.1|CRAFT_DB_SERVER=db|' .env \
    && sed -i '/^CRAFT_DB_DATABASE=/c\CRAFT_DB_DATABASE=craftcms' .env \
    && sed -i '/^CRAFT_DB_PASSWORD=/c\CRAFT_DB_PASSWORD=root' .env \
    && chown -R www-data:www-data /var/www/html \
    && sed -i 's|DocumentRoot /var/www/html|DocumentRoot /var/www/html/web|g' /etc/apache2/sites-enabled/000-default.conf \
    && a2enmod rewrite

RUN set -ex \
    && mkdir -p /var/lib/php/sessions \
    && chown www-data:www-data /var/lib/php/sessions \
    && chmod 1733 /var/lib/php/sessions \
    && { \
        echo "max_execution_time = 300"; \
        echo "ignore_user_abort = On"; \
        echo "session.save_path = /var/lib/php/sessions"; \
    } > /usr/local/etc/php/conf.d/overrides.ini

# Plant local.txt flag
RUN echo "a3f5b8c2d1e4f6a7b9c0d2e3f4a5b6c7" > /var/www/local.txt \
    && chmod 0644 /var/www/local.txt \
    && chown www-data:www-data /var/www/local.txt

# Install netcat for pivot relay (learner will need it)
RUN apt-get update && apt-get install -y --no-install-recommends netcat-openbsd && rm -rf /var/lib/apt/lists/*
