FROM php:5.6-apache

# 1. Переключаем apt на архив Debian
# 2. Удаляем несуществующий репозиторий stretch-updates
# 3. Отключаем проверку срока действия метаданных
# 4. Разрешаем установку неаутентифицированных пакетов (ключи архива истекли)
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list \
    && sed -i 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' /etc/apt/sources.list \
    && sed -i '/stretch-updates/d' /etc/apt/sources.list \
    && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until \
    && echo 'APT::Get::AllowUnauthenticated "true";' > /etc/apt/apt.conf.d/99allow-unauthenticated

RUN apt-get update && apt-get install -y libxml2-dev \
    && docker-php-ext-install mysqli mbstring xml

RUN a2enmod rewrite

COPY joomla/ /var/www/html/
RUN chown -R www-data:www-data /var/www/html
