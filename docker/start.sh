#!/bin/sh
set -e

cd /var/www/html

# Laravel needs a 32-byte "base64:" key. Render generates a random secret
# (APP_KEY_SEED); derive a stable key from it unless APP_KEY is already set.
if [ -z "$APP_KEY" ] && [ -n "$APP_KEY_SEED" ]; then
    APP_KEY=$(php -r 'echo "base64:".base64_encode(hash("sha256", getenv("APP_KEY_SEED"), true));')
    export APP_KEY
fi

# Listen on the port Render provides
PORT="${PORT:-10000}"
sed -ri "s/^Listen .*/Listen ${PORT}/" /etc/apache2/ports.conf
sed -ri "s/<VirtualHost \*:[0-9]+>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf

php artisan migrate --force
# Load the demo accounts, categories and sample incidents the first time only
php artisan app:seed-if-empty
php artisan config:cache
php artisan route:cache
php artisan view:cache

chown -R www-data:www-data storage bootstrap/cache

exec apache2-foreground
