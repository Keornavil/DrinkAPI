import Fluent
import Vapor

final class DrinkIngredient: Model {
    static let schema = "drink_ingredients"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "drink_id")
    var drink: Drink

    @Parent(key: "ingredient_id")
    var ingredient: Ingredient

    init() {}

    init(id: UUID? = nil, drinkID: Drink.IDValue, ingredientID: Ingredient.IDValue) {
        self.id = id
        self.$drink.id = drinkID
        self.$ingredient.id = ingredientID
    }
}

extension DrinkIngredient: @unchecked Sendable {}
