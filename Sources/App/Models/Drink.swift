import Fluent
import Vapor

final class Drink: Model, Content {
    static let schema = "drinks"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String
    
    @OptionalField(key: "name_en")
    var nameEN: String?
    
    @OptionalField(key: "name_ru")
    var nameRU: String?

    @Field(key: "recipe")
    var recipe: String
    
    @OptionalField(key: "recipe_en")
    var recipeEN: String?
    
    @OptionalField(key: "recipe_ru")
    var recipeRU: String?

    @Field(key: "image_url")
    var imageURL: String

    @Parent(key: "category_id")
    var category: Category

    @Siblings(through: DrinkIngredient.self, from: \.$drink, to: \.$ingredient)
    var ingredients: [Ingredient]

    init() {}

    init(
        id: UUID? = nil,
        name: String,
        nameEN: String? = nil,
        nameRU: String? = nil,
        recipe: String,
        recipeEN: String? = nil,
        recipeRU: String? = nil,
        imageURL: String,
        categoryID: Category.IDValue
    ) {
        self.id = id
        self.name = name
        self.nameEN = nameEN
        self.nameRU = nameRU
        self.recipe = recipe
        self.recipeEN = recipeEN
        self.recipeRU = recipeRU
        self.imageURL = imageURL
        self.$category.id = categoryID
    }

    func localizedName(for language: AppLanguage) -> String {
        switch language {
        case .en:
            return self.nameEN ?? self.name
        case .ru:
            return self.nameRU ?? self.nameEN ?? self.name
        }
    }

    func localizedRecipe(for language: AppLanguage) -> String {
        switch language {
        case .en:
            return self.recipeEN ?? self.recipe
        case .ru:
            return self.recipeRU ?? self.recipeEN ?? self.recipe
        }
    }
}

extension Drink: @unchecked Sendable {}
