# DrinkAPI GET API

Base URL:

```text
https://drinkapi.onrender.com
```

## Общие параметры

### `lang`

Язык ответа.

```text
en
ru
```

Если `lang` не передан, используется `en`.

Пример:

```http
GET /categories?lang=ru
```

Ошибка:

```http
400 Bad Request
```

если `lang` не `en` и не `ru`.

## Общие структуры ответа

### Category

```json
{
  "id": "UUID",
  "name": "string",
  "kind": "nonAlcoholic | alcoholic"
}
```

### Drink

```json
{
  "id": "UUID",
  "name": "string",
  "recipe": "string",
  "imageUrl": "string",
  "categoryId": "UUID",
  "ingredients": ["string"]
}
```

## GET /

Проверка, что сервер работает.

Запрос:

```http
GET /
```

Ответ `200 OK`:

```text
DrinkAPI is running
```

## GET /categories

Получить список категорий.

Запрос:

```http
GET /categories?lang=ru
```

Ответ `200 OK`:

```json
[
  {
    "id": "86EF06E3-22AC-4EC8-B396-04ED2949180E",
    "name": "Горячие безалкогольные напитки",
    "kind": "nonAlcoholic"
  },
  {
    "id": "EB402611-4DFC-490E-BEE2-F59500353CC2",
    "name": "Классические коктейли",
    "kind": "alcoholic"
  }
]
```

## GET /categories?kind=...

Получить категории с фильтром по типу.

Доступные значения `kind`:

```text
nonAlcoholic
alcoholic
```

Запрос:

```http
GET /categories?lang=ru&kind=nonAlcoholic
```

Ответ `200 OK`:

```json
[
  {
    "id": "86EF06E3-22AC-4EC8-B396-04ED2949180E",
    "name": "Горячие безалкогольные напитки",
    "kind": "nonAlcoholic"
  }
]
```

Ошибка:

```http
400 Bad Request
```

если `kind` не `nonAlcoholic` и не `alcoholic`.

## GET /categories/grouped

Получить категории, сгруппированные по секциям.

Запрос:

```http
GET /categories/grouped?lang=ru
```

Ответ `200 OK`:

```json
{
  "sections": [
    {
      "title": "Безалкогольные",
      "kind": "nonAlcoholic",
      "categories": [
        {
          "id": "86EF06E3-22AC-4EC8-B396-04ED2949180E",
          "name": "Горячие безалкогольные напитки",
          "kind": "nonAlcoholic"
        }
      ]
    },
    {
      "title": "Алкогольные",
      "kind": "alcoholic",
      "categories": [
        {
          "id": "EB402611-4DFC-490E-BEE2-F59500353CC2",
          "name": "Классические коктейли",
          "kind": "alcoholic"
        }
      ]
    }
  ]
}
```

## GET /categories/:categoryID/drinks

Получить напитки конкретной категории.

Запрос:

```http
GET /categories/{categoryID}/drinks?lang=ru
```

Ответ `200 OK`:

```json
[
  {
    "id": "UUID",
    "name": "Капучино",
    "recipe": "Сварите эспрессо, вспеньте молоко. Соедините и завершите молочной пенкой.",
    "imageUrl": "https://example.com/image.jpg",
    "categoryId": "UUID",
    "ingredients": ["эспрессо", "молоко", "молочная пенка"]
  }
]
```

Если в категории нет напитков:

```json
[]
```

Ошибка:

```http
400 Bad Request
```

если `categoryID` не UUID.

## GET /drinks/:drinkID

Получить один напиток по ID.

Запрос:

```http
GET /drinks/{drinkID}?lang=ru
```

Ответ `200 OK`:

```json
{
  "id": "UUID",
  "name": "Мохито",
  "recipe": "Смешайте ром, лайм и мяту...",
  "imageUrl": "https://example.com/image.jpg",
  "categoryId": "UUID",
  "ingredients": ["мята", "лайм", "ром"]
}
```

Ошибки:

```http
400 Bad Request
```

если `drinkID` не UUID.

```http
404 Not Found
```

если напиток не найден.

## GET /drinks/search

Поиск напитков по ингредиентам.

По умолчанию поиск глобальный: сервер ищет по всем напиткам.

### Один ингредиент

```http
GET /drinks/search?lang=ru&ingredient=молоко
```

### Несколько ингредиентов

```http
GET /drinks/search?lang=ru&ingredient=молоко&ingredient=мята
```

### Поиск внутри категории

Чтобы искать только внутри конкретной категории, передайте `categoryId`.

```http
GET /drinks/search?lang=ru&categoryId={categoryID}&ingredient=молоко
```

Можно комбинировать с несколькими ингредиентами и `mode`.

```http
GET /drinks/search?lang=ru&categoryId={categoryID}&ingredient=молоко&ingredient=мята&mode=and
```

### Legacy-формат

```http
GET /drinks/search?lang=en&ingredients=milk,mint
```

### Режим поиска

`mode=or` - напиток подходит, если содержит хотя бы один ингредиент.

`mode=and` - напиток подходит, если содержит все ингредиенты.

Если `mode` не передан, используется `or`.

Пример:

```http
GET /drinks/search?lang=ru&ingredient=молоко&mode=or
```

Ответ `200 OK`:

```json
[
  {
    "id": "UUID",
    "name": "Капучино",
    "recipe": "Сварите эспрессо, вспеньте молоко. Соедините и завершите молочной пенкой.",
    "imageUrl": "https://example.com/image.jpg",
    "categoryId": "UUID",
    "ingredients": ["эспрессо", "молоко", "молочная пенка"]
  }
]
```

Если ничего не найдено:

```json
[]
```

Важно: поиск учитывает `lang`.

```text
lang=en -> ingredient=milk
lang=ru -> ingredient=молоко
```

Ошибки:

```http
400 Bad Request
```

если ингредиенты не переданы.

```http
400 Bad Request
```

если `mode` не `or` и не `and`.

```http
400 Bad Request
```

если `categoryId` не UUID.

```http
400 Bad Request
```

если `lang` не `en` и не `ru`.
