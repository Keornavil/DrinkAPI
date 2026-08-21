import Fluent
import FluentPostgresDriver
import Vapor

enum ConfigureError: Error {
    case missingDatabaseURL
    case invalidDatabaseURL(String)
}

// configures your application
public func configure(_ app: Application) async throws {
    // Uncomment to serve files from /Public folder
    // app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))

    guard let databaseURL = Environment.get("DATABASE_URL") else {
        throw ConfigureError.missingDatabaseURL
    }
    guard let url = URL(string: databaseURL) else {
        throw ConfigureError.invalidDatabaseURL(databaseURL)
    }

    try app.databases.use(.postgres(url: url), as: .psql)

    app.migrations.add(CreateCategory())
    app.migrations.add(CreateIngredient())
    app.migrations.add(CreateDrink())
    app.migrations.add(CreateDrinkIngredient())
    app.migrations.add(AddLocalizationFields())
    app.migrations.add(AddCategoryKind())
    app.migrations.add(BackfillCategoryLocalization())
    app.migrations.add(SeedInitialData())
    app.migrations.add(CreateTranslationTables())
    app.migrations.add(BackfillTranslationTables())

    try await app.autoMigrate()

    // register routes
    try routes(app)
}
