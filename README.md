# Notes API · Практика CI/CD

[![Notes CI](https://github.com/w3L1k/hits-go-cicd/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/w3L1k/hits-go-cicd/actions/workflows/ci.yml)
[![Documentation](https://github.com/w3L1k/hits-go-cicd/actions/workflows/pages.yml/badge.svg)](https://github.com/w3L1k/hits-go-cicd/actions/workflows/pages.yml)

[Документация](https://w3l1k.github.io/hits-go-cicd/) · [Журнал сборок](https://github.com/w3L1k/hits-go-cicd/issues/1) · [Релизы](https://github.com/w3L1k/hits-go-cicd/releases) · [Pull Requests](https://github.com/w3L1k/hits-go-cicd/pulls?q=is%3Apr)

Сервис создаёт, ищет, обновляет и удаляет заметки. Основа проекта — [go-app из учебного репозитория HITS ТГУ](https://github.com/somnoynadno/hits-docker-practice/tree/61f48dd1603773436704de926f0f13ce511fdefa/go-app), [лицензия MIT](LICENSE). В этой версии подключение к PostgreSQL выполняется при старте сервера, добавлены проверка ID, таймауты HTTP, маршрут `/version` и автоматические тесты.

## Быстрый запуск

Нужны Go 1.26, Docker Compose v2 с поддержкой linux/amd64, Bash, openssl, shasum, curl и jq.

```bash
git clone https://github.com/w3L1k/hits-go-cicd.git
cd hits-go-cicd
go test -race ./...
export DB_PASSWORD="$(openssl rand -hex 24)"
export DOCKER_DEFAULT_PLATFORM=linux/amd64
./scripts/build.sh local
docker compose up --build --wait
./scripts/smoke.sh
curl -fsS http://127.0.0.1:8080/version
docker compose down
```

Сохраните пароль при повторном использовании тома PostgreSQL. Файл `.env-example` содержит переменные для запуска Go без Compose. Подробности и примеры запросов есть в [руководстве](site/docs/start.md) и [справочнике API](site/docs/api.md).

## Устройство пайплайна

1. [Notes CI](.github/workflows/ci.yml) вычисляет [план](scripts/plan.sh), проверяет форматирование, код Go, shell-скрипты и YAML. Unit-тесты с детектором гонок запускаются при push во все ветки, кроме `master`. Gosec анализирует Go-код, Gitleaks сканирует историю. В Pull Request публикуется сводка Code Quality.
2. [Сборка](scripts/build.sh) создаёт статический бинарник Linux amd64 и записывает версию. Syft формирует CycloneDX SBOM. Задачи передают файлы через артефакт `notes-linux-amd64`.
3. Матрица вызывает [переиспользуемый workflow](.github/workflows/deploy.yml) для каждого выбранного окружения. На отдельной временной VM GitHub Actions он сверяет SHA-256, запускает API и PostgreSQL, выполняет [HTTP-проверки](scripts/smoke.sh), сохраняет протокол и удаляет стенд. Постоянного сервера приложения нет.
4. После успешной проверки тега [скрипт релиза](scripts/release.sh) публикует GitHub Release со списком коммитов и файлами. [Обработчик workflow_run](.github/workflows/notify.yml) отправляет Markdown-уведомления в Issue через GitHub REST API.
5. [Documentation](.github/workflows/pages.yml) собирает Docusaurus при изменениях в `site/` и публикует сайт из master. Локальная сборка — `cd site && npm ci && npm run build`.

| Условие | Контуры |
|---|---|
| `feature/*` или `fix/*` | dev |
| `develop` | dev, test |
| `master` | test |
| `vX.Y.Z` на коммите из master | dev, test, prod |
| Другие ветки и Pull Request | Без деплоя |

Для повторения в форке включите GitHub Pages с источником GitHub Actions, обновите адрес в `site/docusaurus.config.js` и задайте Actions variable `DEPLOY_ENABLED=true`. Пароль базы генерируется заново на каждой VM. Используется встроенный `GITHUB_TOKEN`. Расписание — по понедельникам в 03:17 UTC. Правила изменений и ручного запуска описаны [в документации](site/docs/pipeline.md).
