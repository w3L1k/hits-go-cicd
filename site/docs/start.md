---
slug: /
sidebar_label: Локальный запуск
---
# API заметок на Go

Сервис сохраняет заметки в PostgreSQL и ищет их по заголовку или тексту. В основе лежит [go-app из практикума HITS](https://github.com/somnoynadno/hits-docker-practice/tree/61f48dd1603773436704de926f0f13ce511fdefa/go-app). Здесь можно повторить проверку, которую выполняет GitHub Actions.

## Запуск в Docker

Для сборки нужны Go 1.26, Docker Compose v2, Bash и `shasum`. Для проверки понадобятся curl и jq. Команды рассчитаны на Linux или macOS с поддержкой контейнеров linux/amd64.

```bash
git clone https://github.com/w3L1k/hits-go-cicd.git
cd hits-go-cicd
export DB_PASSWORD="$(openssl rand -hex 24)"
export DOCKER_DEFAULT_PLATFORM=linux/amd64
./scripts/build.sh local
docker compose up --build --wait
./scripts/smoke.sh
```

Скрипт сверит ответ `GET /version` с файлом `dist/VERSION`, создаст заметку, найдёт и изменит её, затем удалит и проверит код 404. При успехе последняя строка будет `PASS delete and 404`.

## Остановка и повторный запуск

`docker compose down` останавливает сервис и сохраняет том базы. Для повторного запуска используйте тот же пароль. Команда `docker compose down -v` удалит и данные из тома.

:::note
API слушает только локальный порт 8080 на хосте. На GitHub Pages размещена документация. В Actions каждый стенд работает до конца своей задачи.
:::
