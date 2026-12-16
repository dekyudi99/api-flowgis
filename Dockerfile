FROM php:8.3-fpm-alpine

RUN sed -i 's/dl-cdn.alpinelinux.org/mirrors.edge.kernel.org/g' /etc/apk/repositories && \
    apk update && \
    apk add --no-cache \
    git \
    curl \
    libpng-dev \
    libxml2-dev \
    zip \
    unzip \
    libzip-dev \
    oniguruma-dev \
    postgresql-dev \
    mysql-client \
    gdal \
    gdal-tools \
    nginx

RUN docker-php-ext-install -j$(nproc) pdo pdo_mysql pdo_pgsql mbstring gd bcmath zip exif

COPY php-custom.ini /usr/local/etc/php/conf.d/php-custom.ini
COPY nginx.conf /etc/nginx/http.d/default.conf

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

COPY composer.json composer.lock* ./

RUN composer install --no-dev --no-interaction --prefer-dist --no-scripts --no-autoloader

COPY . .

RUN composer dump-autoload --optimize

RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache && \
    mkdir -p /run/nginx

EXPOSE 8000

CMD ["sh", "-c", "php-fpm -D && exec nginx -g 'daemon off;'"]
