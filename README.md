# DrinkAPI

[![CI](https://github.com/Keornavil/DrinkAPI/actions/workflows/test-template.yml/badge.svg?branch=main)](https://github.com/Keornavil/DrinkAPI/actions/workflows/test-template.yml)

Backend API на `Vapor` для каталога напитков с масштабируемой локализацией, PostgreSQL и CI/CD.

Live URL: `https://drinkapi.onrender.com`

## Что реализовано

- Публичный API для чтения категорий и напитков.
- Поиск напитков по ингредиентам (`OR`/`AND`).
- Локализация ответов через `lang` (`en`, `ru`, `de` и другие языковые коды).
- Отдельные таблицы переводов: один напиток имеет несколько локализаций без дублирования сущности.
- Админ-эндпоинты для добавления категорий, ингредиентов и напитков.
- Автомиграции и seed-данные при старте приложения.
- Деплой на Render через Docker.

## Стек

- Swift 6
- Vapor 4
- Fluent + FluentPostgresDriver
- PostgreSQL
- GitHub Actions (build + test)
- Render (deploy)

## Структура проекта

- `Sources/App/configure.swift` - конфигурация приложения, БД, миграции.
- `Sources/App/routes.swift` - регистрация HTTP-роутов.
- `Sources/App/Controllers/` - обработчики API.
- `Sources/App/Models/` - модели Fluent.
- `Sources/App/Migrations/` - миграции и seed.
- `Tests/AppTests/AppTests.swift` - интеграционные тесты API.

## API обзор

Публичные:

- `GET /` - healthcheck (`DrinkAPI is running`).
- `GET /categories`
- `GET /categories?kind=nonAlcoholic|alcoholic`
- `GET /categories/grouped`
- `GET /categories/:categoryID/drinks`
- `GET /drinks/:drinkID`
- `GET /drinks/search?q=...` - поиск по названию напитка и ингредиентам
- `GET /drinks/search?ingredient=...&mode=or|and` - точный поиск по ингредиентам
- `GET /drinks/search?categoryId=...&ingredient=...` - поиск внутри категории
- legacy-формат поиска: `GET /drinks/search?ingredients=lemon,mint&mode=or`

Админ (требует заголовок `X-Admin-Token`):

- `POST /admin/categories`
- `POST /admin/ingredients`
- `POST /admin/drinks`
- `PUT /admin/category-kinds/:kind/translations/:languageCode`
- `PUT /admin/categories/:categoryID/translations/:languageCode`
- `PUT /admin/drinks/:drinkID/translations/:languageCode`
- `PUT /admin/ingredients/:ingredientID/translations/:languageCode`

## Примеры запросов

```bash
curl https://drinkapi.onrender.com/
curl "https://drinkapi.onrender.com/categories?lang=ru"
curl "https://drinkapi.onrender.com/drinks/search?lang=ru&q=капучино"
curl "https://drinkapi.onrender.com/drinks/search?lang=en&ingredient=milk&mode=or"
curl "https://drinkapi.onrender.com/drinks/search?lang=ru&categoryId=<CATEGORY_ID>&ingredient=молоко"
```

### Поиск по ингредиентам и язык

Поиск учитывает выбранный язык через `lang`.

- `lang=en` - ингредиенты нужно передавать на английском: `milk`, `mint`, `lime`.
- `lang=ru` - ингредиенты нужно передавать на русском: `молоко`, `мята`, `лайм`.

Если `lang` не передан, используется `en`.
Если перевод на запрошенный язык отсутствует, API возвращает английский вариант.

```bash
curl "https://drinkapi.onrender.com/drinks/search?lang=en&ingredient=milk"
curl "https://drinkapi.onrender.com/drinks/search?lang=ru&ingredient=молоко"
```

Новый язык добавляется к существующей сущности отдельным переводом. Например:

```bash
curl -X PUT "https://drinkapi.onrender.com/admin/drinks/<DRINK_ID>/translations/de" \
  -H "Content-Type: application/json" \
  -H "X-Admin-Token: <ADMIN_TOKEN>" \
  -d '{
    "name": "Cappuccino",
    "recipe": "Espresso zubereiten, Milch aufschäumen und eingießen."
  }'
```

```bash
curl -X POST "https://drinkapi.onrender.com/admin/categories" \
  -H "Content-Type: application/json" \
  -H "X-Admin-Token: <ADMIN_TOKEN>" \
  -d '{
    "name": "Mocktails",
    "nameEn": "Mocktails",
    "nameRu": "Моктейли",
    "kind": "nonAlcoholic"
  }'
```

## Локальный запуск

1. Поднимите PostgreSQL.
2. Установите переменные окружения:

```bash
export DATABASE_URL='postgresql://vapor_username:vapor_password@localhost:5432/vapor_database'
export ADMIN_TOKEN='change-me'
```

3. Запустите сервис:

```bash
swift run DrinkAPI
```

Приложение при старте автоматически выполняет миграции и сид.

## Тесты

```bash
export DATABASE_URL='postgresql://vapor_username:vapor_password@localhost:5432/vapor_database'
swift test
```

## Docker / Render

Локально через Docker Compose:

```bash
docker compose up --build
```

Для Render важны переменные:

- `DATABASE_URL` (для Render Postgres лучше использовать `Internal Database URL`, при необходимости с `?sslmode=disable`)
- `ADMIN_TOKEN`

## Seed данные

- Категории: 14
- Напитки: 28
- Ингредиенты: базовый список с локализацией `en/ru`
