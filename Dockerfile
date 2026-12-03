FROM node:24-bookworm-slim AS assets
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY vite.config.js ./
COPY resources/ ./resources/
RUN npm run build

FROM php:8.4-apache-bookworm
WORKDIR /var/www/html
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip \
    && rm -rf /var/lib/apt/lists/* \
    && a2enmod rewrite \
    && sed -i -e 's/<VirtualHost \*:80>/<VirtualHost *:*>/' \
        -e 's!/var/www/html!/var/www/html/public!g' /etc/apache2/sites-available/000-default.conf \
    && printf '%s\n' '<Directory /var/www/html/public>' '    AllowOverride All' '</Directory>' \
        > /etc/apache2/conf-available/laravel.conf \
    && a2enconf laravel
COPY . .
RUN mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views \
    && composer install --no-dev --prefer-dist --no-interaction --optimize-autoloader \
    && chown -R www-data:www-data storage bootstrap/cache
COPY --from=assets /app/public/build ./public/build

ENV APP_ENV=production APP_DEBUG=false SESSION_DRIVER=file CACHE_STORE=file QUEUE_CONNECTION=sync
EXPOSE 10000
CMD ["sh", "-c", "printf 'Listen 0.0.0.0:%s\n' \"${PORT:-10000}\" > /etc/apache2/ports.conf && exec apache2-foreground"]
