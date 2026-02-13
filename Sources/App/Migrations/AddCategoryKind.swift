import Fluent
import SQLKit

struct AddCategoryKind: AsyncMigration {
    func prepare(on database: any Database) async throws {
        if let sql = database as? any SQLDatabase {
            try await sql.raw("""
                ALTER TABLE "categories"
                ADD COLUMN IF NOT EXISTS "kind" TEXT NOT NULL DEFAULT 'nonAlcoholic'
                """).run()
        } else {
            try await database.schema(Category.schema)
                .field("kind", .string, .required, .sql(.default("nonAlcoholic")))
                .update()
        }
    }

    func revert(on database: any Database) async throws {
        if let sql = database as? any SQLDatabase {
            try await sql.raw("""
                ALTER TABLE "categories"
                DROP COLUMN IF EXISTS "kind"
                """).run()
        } else {
            try await database.schema(Category.schema)
                .deleteField("kind")
                .update()
        }
    }
}
