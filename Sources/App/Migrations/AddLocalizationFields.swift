import Fluent

struct AddLocalizationFields: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Category.schema)
            .field("name_en", .string)
            .field("name_ru", .string)
            .update()

        try await database.schema(Ingredient.schema)
            .field("name_en", .string)
            .field("name_ru", .string)
            .update()

        try await database.schema(Drink.schema)
            .field("name_en", .string)
            .field("name_ru", .string)
            .field("recipe_en", .string)
            .field("recipe_ru", .string)
            .update()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Drink.schema)
            .deleteField("name_en")
            .deleteField("name_ru")
            .deleteField("recipe_en")
            .deleteField("recipe_ru")
            .update()

        try await database.schema(Ingredient.schema)
            .deleteField("name_en")
            .deleteField("name_ru")
            .update()

        try await database.schema(Category.schema)
            .deleteField("name_en")
            .deleteField("name_ru")
            .update()
    }
}
