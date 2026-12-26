FROM php:8.3-apache

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libzip-dev \
    zip \
    unzip \
    git \
    && rm -rf /var/lib/apt/lists/*

# Configure and install PHP extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    gd \
    mysqli \
    pdo \
    pdo_mysql \
    zip

# Enable Apache modules
RUN a2enmod rewrite headers

# Use production PHP configuration and hide errors from visitors
RUN cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"
COPY docker/php/zz-travianz.ini "$PHP_INI_DIR/conf.d/zz-travianz.ini"

# Include the actual game source in the image.
# The local docker-compose bind mount is not available on hosted platforms.
WORKDIR /var/www/html
COPY --chown=www-data:www-data . /var/www/html/

# The installer writes GameEngine/config.php and runtime state under var/.
RUN mkdir -p /var/www/html/var /var/www/html/GameEngine/Prevention \
    && chown -R www-data:www-data /var/www/html \
    && chmod 775 /var/www/html/var /var/www/html/GameEngine/Prevention

EXPOSE 80
CMD ["apache2-foreground"]
