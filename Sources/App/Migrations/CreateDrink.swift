import Fluent

struct CreateDrink: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Drink.schema)
            .id()
            .field("name", .string, .required)
            .field("recipe", .string, .required)
            .field("image_url", .string, .required)
            .field("category_id", .uuid, .required, .references(Category.schema, "id", onDelete: .cascade))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Drink.schema).delete()
    }
}
