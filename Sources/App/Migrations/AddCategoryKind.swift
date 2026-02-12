import Fluent

struct AddCategoryKind: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Category.schema)
            .field("kind", .string, .required, .sql(.default("nonAlcoholic")))
            .update()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Category.schema)
            .deleteField("kind")
            .update()
    }
}
