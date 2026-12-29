# Joomla 2.5.28 — локальное окружение (Docker Compose)

Проект разворачивает Joomla 2.5.28 в двух контейнерах:

- **joomla** — Apache + PHP 5.6 (собирается из `Dockerfile`), сайт на порту `8080`
- **db** — MySQL 5.6, база `joomla`, пользователь `joomla`

## Требования

- Docker
- Docker Compose (плагин `docker compose`, v2)

## Структура проекта

```
.
├── docker-compose.yml   # описание сервисов
├── Dockerfile           # образ Joomla (PHP 5.6 + Apache)
├── joomla/              # файлы сайта (копируются в /var/www/html)
└── joomla_2.5.28.zip    # исходный дистрибутив Joomla
```

## Запуск

```bash
# Собрать образ (если нужно) и поднять контейнеры в фоне
docker compose up -d --build

# Поднять без пересборки (обычный запуск)
docker compose up -d
```

После запуска сайт доступен по адресу:

- **Сайт:** http://localhost:8080
- **Админка:** http://localhost:8080/administrator

Первый запуск: `db` должен пройти healthcheck, поэтому `joomla` стартует через несколько секунд после него.

## Проверка состояния

```bash
# Список контейнеров проекта и их статус
docker compose ps

# Список всех проектов Compose
docker compose ls

# Логи всех сервисов (в реальном времени)
docker compose logs -f

# Логи конкретного сервиса
docker compose logs -f joomla
docker compose logs -f db
```

Ожидаемое состояние: оба контейнера `Up`, у `db` статус `healthy`, порт `0.0.0.0:8080->80/tcp`.

## Остановка

```bash
# Остановить контейнеры, не удаляя их (данные сохраняются)
docker compose stop

# Перезапустить контейнеры
docker compose restart

# Остановить и удалить контейнеры и сеть (volume с БД СОХРАНЯЕТСЯ)
docker compose down
```

> ⚠️ **Не используйте `docker compose down -v`** — флаг `-v` удалит анонимный
> volume с базой данных, и Joomla придётся устанавливать заново.

## Пересборка образа

Нужна после правок `Dockerfile` или файлов в `joomla/`:

```bash
docker compose up -d --build
```

## Полезные команды

```bash
# Зайти в контейнер Joomla (shell)
docker compose exec joomla bash

# Зайти в контейнер MySQL
docker compose exec db bash

# Выполнить SQL-запрос к базе
docker compose exec db mysql -uroot -proot_pass joomla -e "SHOW TABLES;"

# Сделать дамп базы данных
docker compose exec db mysqldump -uroot -proot_pass joomla > joomla_backup.sql

# Восстановить базу из дампа
docker compose exec -T db mysql -uroot -proot_pass joomla < joomla_backup.sql

# Скопировать файл из контейнера (например, configuration.php)
docker compose cp joomla:/var/www/html/configuration.php ./configuration.php

# Посмотреть использованные volume
docker volume ls
```

## Параметры подключения к БД (для установщика Joomla)

| Параметр        | Значение      |
|-----------------|---------------|
| Host            | `db`          |
| Database        | `joomla`      |
| User            | `joomla`      |
| Password        | `joomla_pass` |
| Root password   | `root_pass`   |

## Переменные окружения

Задаются в `docker-compose.yml` в сервисе `db`:

- `MYSQL_ROOT_PASSWORD` — пароль root
- `MYSQL_DATABASE` — имя базы
- `MYSQL_USER` / `MYSQL_PASSWORD` — пользователь и пароль Joomla
