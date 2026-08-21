import Vapor

struct CreateCategoryRequest: Content {
    let name: String
    let nameEn: String?
    let nameRu: String?
    let kind: String
}

struct CreateIngredientRequest: Content {
    let name: String
    let nameEn: String?
    let nameRu: String?
}

struct CreateDrinkRequest: Content {
    let name: String
    let nameEn: String?
    let nameRu: String?
    let recipe: String
    let recipeEn: String?
    let recipeRu: String?
    let imageUrl: String
    let categoryId: UUID
    let ingredientIds: [UUID]?
}

struct UpsertCategoryKindTranslationRequest: Content {
    let title: String
}

struct UpsertCategoryTranslationRequest: Content {
    let name: String
}

struct UpsertDrinkTranslationRequest: Content {
    let name: String
    let recipe: String
}

struct UpsertIngredientTranslationRequest: Content {
    let name: String
}
