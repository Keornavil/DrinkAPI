import Foundation
import Fluent

final class CategoryKindTranslation: Model {
    static let schema = "category_kind_translations"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "kind")
    var kind: CategoryKind

    @Field(key: "language_code")
    var languageCode: String

    @Field(key: "title")
    var title: String

    init() {}

    init(id: UUID? = nil, kind: CategoryKind, languageCode: String, title: String) {
        self.id = id
        self.kind = kind
        self.languageCode = languageCode
        self.title = title
    }
}

final class CategoryTranslation: Model {
    static let schema = "category_translations"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "category_id")
    var category: Category

    @Field(key: "language_code")
    var languageCode: String

    @Field(key: "name")
    var name: String

    init() {}

    init(id: UUID? = nil, categoryID: UUID, languageCode: String, name: String) {
        self.id = id
        self.$category.id = categoryID
        self.languageCode = languageCode
        self.name = name
    }
}

final class DrinkTranslation: Model {
    static let schema = "drink_translations"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "drink_id")
    var drink: Drink

    @Field(key: "language_code")
    var languageCode: String

    @Field(key: "name")
    var name: String

    @Field(key: "recipe")
    var recipe: String

    init() {}

    init(
        id: UUID? = nil,
        drinkID: UUID,
        languageCode: String,
        name: String,
        recipe: String
    ) {
        self.id = id
        self.$drink.id = drinkID
        self.languageCode = languageCode
        self.name = name
        self.recipe = recipe
    }
}

final class IngredientTranslation: Model {
    static let schema = "ingredient_translations"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "ingredient_id")
    var ingredient: Ingredient

    @Field(key: "language_code")
    var languageCode: String

    @Field(key: "name")
    var name: String

    init() {}

    init(id: UUID? = nil, ingredientID: UUID, languageCode: String, name: String) {
        self.id = id
        self.$ingredient.id = ingredientID
        self.languageCode = languageCode
        self.name = name
    }
}

extension CategoryKindTranslation: @unchecked Sendable {}
extension CategoryTranslation: @unchecked Sendable {}
extension DrinkTranslation: @unchecked Sendable {}
extension IngredientTranslation: @unchecked Sendable {}

enum TranslationLoader {
    static func loadIngredientTranslations(
        for drinks: [Drink],
        on database: any Database
    ) async throws {
        let ingredients = drinks.flatMap(\.ingredients)
        let ingredientIDs = ingredients.compactMap(\.id)
        guard !ingredientIDs.isEmpty else { return }

        let translations = try await IngredientTranslation.query(on: database)
            .filter(\.$ingredient.$id ~~ ingredientIDs)
            .all()
        let grouped = Dictionary(grouping: translations, by: \.$ingredient.id)

        for ingredient in ingredients {
            guard let ingredientID = ingredient.id else { continue }
            ingredient.$translations.value = grouped[ingredientID] ?? []
        }
    }
}
