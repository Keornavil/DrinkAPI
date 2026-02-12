import Fluent

struct CreateIngredient: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Ingredient.schema)
            .id()
            .field("name", .string, .required)
            .unique(on: "name")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Ingredient.schema).delete()
    }
}
