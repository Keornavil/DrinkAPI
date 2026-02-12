# DrinkAPI

Backend API на Vapor для каталога напитков.

## Что делает проект

Сервис хранит и отдает данные о:
- категориях напитков,
- напитках,
- ингредиентах,
- связях напиток <-> ингредиент.

API реализовано в read-only режиме (получение и поиск данных).

## Технологии

- Swift 6+
- Vapor 4
- Fluent
- PostgreSQL

## Запуск локально

1. Поднимите PostgreSQL.
2. Установите переменную окружения `DATABASE_URL`.
3. Запустите приложение.

Пример:

```bash
export DATABASE_URL='postgresql://vapor_username:vapor_password@localhost:5432/vapor_database'
swift run DrinkAPI
```

При запуске приложение автоматически выполняет миграции.

## Docker Compose

```bash
docker compose up --build
```

Сервер будет доступен на `http://localhost:8080`.

## API

### Язык ответов
- Все read-only endpoint'ы поддерживают `lang=en|ru`.
- По умолчанию используется `en`.
- Пример: `GET /categories?lang=ru`

### Проверка сервера
- `GET /`

Ответ:

```text
DrinkAPI is running
```

### Категории
- `GET /categories` - список категорий.
- `GET /categories?kind=nonAlcoholic|alcoholic` - фильтрация по типу.
- `GET /categories/grouped` - категории, сгруппированные на безалкогольные и алкогольные.
- `GET /categories/:categoryID/drinks` - напитки внутри категории.

### Админ API (требует `X-Admin-Token`)
Переменная окружения: `ADMIN_TOKEN`.

- `POST /admin/categories`
```json
{
  "name": "Mocktails",
  "nameEn": "Mocktails",
  "nameRu": "Моктейли",
  "kind": "nonAlcoholic"
}
```

- `POST /admin/ingredients`
```json
{
  "name": "milk",
  "nameEn": "milk",
  "nameRu": "молоко"
}
```

- `POST /admin/drinks`
```json
{
  "name": "Milkshake",
  "nameEn": "Milkshake",
  "nameRu": "Молочный коктейль",
  "recipe": "Mix milk and ice cream",
  "recipeEn": "Mix milk and ice cream",
  "recipeRu": "Смешайте молоко и мороженое",
  "imageUrl": "https://example.com/milkshake.jpg",
  "categoryId": "uuid",
  "ingredientIds": ["uuid1", "uuid2"]
}
```

### Напитки
- `GET /drinks/:drinkID` - напиток по UUID.
- `GET /drinks/search?ingredient=...&ingredient=...&mode=or|and` - поиск по ингредиентам.

Поддерживается и старый формат:
- `GET /drinks/search?ingredients=lemon,mint&mode=or`

Для локализованного поиска передавайте `lang` в том же запросе:
- `GET /drinks/search?lang=ru&ingredient=молоко`
- `GET /drinks/search?lang=en&ingredient=milk`

Поиск языко-зависимый: при `lang=ru` сопоставление идет только с русскими названиями ингредиентов, при `lang=en` только с английскими.

### Формат ответа напитка

```json
{
  "id": "uuid",
  "name": "Mojito",
  "recipe": "...",
  "imageUrl": "https://...",
  "categoryId": "uuid",
  "ingredients": ["rum", "mint", "lime"]
}
```

## Тесты

```bash
export DATABASE_URL='postgresql://vapor_username:vapor_password@localhost:5432/vapor_database'
swift test
```

## Seed
При первом запуске автоматически создается базовый набор категорий/ингредиентов/напитков.
Если нужно повторно применить сид, используйте чистую БД или выполните `migrate --revert` и `migrate`.
