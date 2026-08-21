import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "DrinkAPI is running"
    }

    let categoryController = CategoryController()
    app.get("categories", use: categoryController.list)
    app.get("categories", "grouped", use: categoryController.grouped)
    app.get("categories", ":categoryID", "drinks", use: categoryController.drinks)

    let drinkController = DrinkController()
    app.get("drinks", ":drinkID", use: drinkController.get)
    app.get("drinks", "search", use: drinkController.searchByIngredient)

    let admin = app.grouped(AdminTokenMiddleware())
    admin.post("admin", "categories", use: categoryController.create)
    admin.post("admin", "drinks", use: drinkController.create)

    let ingredientController = IngredientController()
    admin.post("admin", "ingredients", use: ingredientController.create)

    let translationController = TranslationController()
    admin.put(
        "admin", "category-kinds", ":kind", "translations", ":languageCode",
        use: translationController.upsertCategoryKind
    )
    admin.put(
        "admin", "categories", ":categoryID", "translations", ":languageCode",
        use: translationController.upsertCategory
    )
    admin.put(
        "admin", "drinks", ":drinkID", "translations", ":languageCode",
        use: translationController.upsertDrink
    )
    admin.put(
        "admin", "ingredients", ":ingredientID", "translations", ":languageCode",
        use: translationController.upsertIngredient
    )
}
