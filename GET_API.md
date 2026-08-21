# DrinkAPI GET API

Base URL:

```text
https://drinkapi.onrender.com
```

## Общие параметры

### `lang`

Язык ответа в формате языкового кода, например:

```text
en
ru
de
pt-BR
```

Если `lang` не передан, используется `en`.
Если корректный код передан, но перевода нет, используется английский перевод.

Пример:

```http
GET /categories?lang=ru
```

Ошибка `400 Bad Request` возвращается только для некорректного формата кода языка.

```http
400 Bad Request
```

Например, `lang=???` некорректен, а `lang=fr` корректен и при отсутствии французского текста вернёт английский.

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

Универсальный поиск напитков.

По умолчанию поиск глобальный: сервер ищет по всем напиткам.

### Общее поле поиска

Используйте `q`, если в приложении одно поле ввода для названия напитка и ингредиентов.

Сервер ищет `q` одновременно:

- в названии напитка;
- в списке ингредиентов.

Поиск частичный: `q=капучино` может вернуть `Капучино` и `Карамельный капучино`.

Поиск по названию:

```http
GET /drinks/search?lang=ru&q=капучино
```

Поиск по ингредиенту:

```http
GET /drinks/search?lang=ru&q=молоко
```

Поиск внутри категории:

```http
GET /drinks/search?lang=ru&categoryId={categoryID}&q=капучино
```

### Точный поиск по ингредиентам

Если нужно искать только по ингредиентам, используйте `ingredient`.

Один ингредиент:

```http
GET /drinks/search?lang=ru&ingredient=молоко
```

Несколько ингредиентов:

```http
GET /drinks/search?lang=ru&ingredient=молоко&ingredient=мята
```

Поиск ингредиентов внутри категории:

```http
GET /drinks/search?lang=ru&categoryId={categoryID}&ingredient=молоко
```

Можно комбинировать `q`, `ingredient`, `categoryId` и `mode`.

```http
GET /drinks/search?lang=ru&categoryId={categoryID}&q=капучино&ingredient=молоко&mode=and
```

Если `categoryId` передан, поиск ограничивается конкретной категорией.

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
lang=de -> ingredient=Milch
```

Ошибки:

```http
400 Bad Request
```

если не переданы ни `q`, ни `ingredient`, ни `ingredients`.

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

если `lang` имеет некорректный формат.
