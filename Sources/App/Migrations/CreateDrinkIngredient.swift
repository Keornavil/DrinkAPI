import Fluent

struct CreateDrinkIngredient: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(DrinkIngredient.schema)
            .id()
            .field("drink_id", .uuid, .required, .references(Drink.schema, "id", onDelete: .cascade))
            .field("ingredient_id", .uuid, .required, .references(Ingredient.schema, "id", onDelete: .cascade))
            .unique(on: "drink_id", "ingredient_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(DrinkIngredient.schema).delete()
    }
}
