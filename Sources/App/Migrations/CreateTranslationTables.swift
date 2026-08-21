import Fluent

struct CreateTranslationTables: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(CategoryKindTranslation.schema)
            .id()
            .field("kind", .string, .required)
            .field("language_code", .string, .required)
            .field("title", .string, .required)
            .unique(on: "kind", "language_code")
            .create()

        try await database.schema(CategoryTranslation.schema)
            .id()
            .field(
                "category_id",
                .uuid,
                .required,
                .references(Category.schema, "id", onDelete: .cascade)
            )
            .field("language_code", .string, .required)
            .field("name", .string, .required)
            .unique(on: "category_id", "language_code")
            .create()

        try await database.schema(DrinkTranslation.schema)
            .id()
            .field(
                "drink_id",
                .uuid,
                .required,
                .references(Drink.schema, "id", onDelete: .cascade)
            )
            .field("language_code", .string, .required)
            .field("name", .string, .required)
            .field("recipe", .string, .required)
            .unique(on: "drink_id", "language_code")
            .create()

        try await database.schema(IngredientTranslation.schema)
            .id()
            .field(
                "ingredient_id",
                .uuid,
                .required,
                .references(Ingredient.schema, "id", onDelete: .cascade)
            )
            .field("language_code", .string, .required)
            .field("name", .string, .required)
            .unique(on: "ingredient_id", "language_code")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(IngredientTranslation.schema).delete()
        try await database.schema(DrinkTranslation.schema).delete()
        try await database.schema(CategoryTranslation.schema).delete()
        try await database.schema(CategoryKindTranslation.schema).delete()
    }
}
