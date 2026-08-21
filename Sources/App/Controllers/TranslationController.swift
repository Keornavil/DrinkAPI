import Fluent
import Vapor

struct TranslationController {
    func upsertCategoryKind(_ req: Request) async throws -> HTTPStatus {
        let language = try language(from: req)
        guard let rawKind = req.parameters.get("kind"),
              let kind = CategoryKind(rawValue: rawKind)
        else {
            throw Abort(.badRequest, reason: "Invalid kind. Use nonAlcoholic or alcoholic")
        }

        let payload = try req.content.decode(UpsertCategoryKindTranslationRequest.self)
        let title = try nonEmpty(payload.title, field: "title")
        let translation = try await CategoryKindTranslation.query(on: req.db)
            .filter(\.$kind == kind)
            .filter(\.$languageCode == language.rawValue)
            .first()
            ?? CategoryKindTranslation(kind: kind, languageCode: language.rawValue, title: title)
        translation.title = title
        try await translation.save(on: req.db)
        return .noContent
    }

    func upsertCategory(_ req: Request) async throws -> HTTPStatus {
        let language = try language(from: req)
        let categoryID = try entityID(named: "categoryID", from: req)
        guard try await Category.find(categoryID, on: req.db) != nil else {
            throw Abort(.notFound, reason: "Category not found")
        }

        let payload = try req.content.decode(UpsertCategoryTranslationRequest.self)
        let name = try nonEmpty(payload.name, field: "name")
        let translation = try await CategoryTranslation.query(on: req.db)
            .filter(\.$category.$id == categoryID)
            .filter(\.$languageCode == language.rawValue)
            .first()
            ?? CategoryTranslation(categoryID: categoryID, languageCode: language.rawValue, name: name)
        translation.name = name
        try await translation.save(on: req.db)
        return .noContent
    }

    func upsertDrink(_ req: Request) async throws -> HTTPStatus {
        let language = try language(from: req)
        let drinkID = try entityID(named: "drinkID", from: req)
        guard try await Drink.find(drinkID, on: req.db) != nil else {
            throw Abort(.notFound, reason: "Drink not found")
        }

        let payload = try req.content.decode(UpsertDrinkTranslationRequest.self)
        let name = try nonEmpty(payload.name, field: "name")
        let recipe = try nonEmpty(payload.recipe, field: "recipe")
        let translation = try await DrinkTranslation.query(on: req.db)
            .filter(\.$drink.$id == drinkID)
            .filter(\.$languageCode == language.rawValue)
            .first()
            ?? DrinkTranslation(
                drinkID: drinkID,
                languageCode: language.rawValue,
                name: name,
                recipe: recipe
            )
        translation.name = name
        translation.recipe = recipe
        try await translation.save(on: req.db)
        return .noContent
    }

    func upsertIngredient(_ req: Request) async throws -> HTTPStatus {
        let language = try language(from: req)
        let ingredientID = try entityID(named: "ingredientID", from: req)
        guard try await Ingredient.find(ingredientID, on: req.db) != nil else {
            throw Abort(.notFound, reason: "Ingredient not found")
        }

        let payload = try req.content.decode(UpsertIngredientTranslationRequest.self)
        let name = try nonEmpty(payload.name, field: "name")
        let translation = try await IngredientTranslation.query(on: req.db)
            .filter(\.$ingredient.$id == ingredientID)
            .filter(\.$languageCode == language.rawValue)
            .first()
            ?? IngredientTranslation(
                ingredientID: ingredientID,
                languageCode: language.rawValue,
                name: name
            )
        translation.name = name
        try await translation.save(on: req.db)
        return .noContent
    }

    private func language(from req: Request) throws -> AppLanguage {
        guard let rawLanguage = req.parameters.get("languageCode"),
              let language = AppLanguage(rawValue: rawLanguage)
        else {
            throw Abort(.badRequest, reason: "Invalid language code")
        }
        return language
    }

    private func entityID(named name: String, from req: Request) throws -> UUID {
        guard let id = req.parameters.get(name, as: UUID.self) else {
            throw Abort(.badRequest, reason: "Invalid \(name)")
        }
        return id
    }

    private func nonEmpty(_ value: String, field: String) throws -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw Abort(.badRequest, reason: "\(field) must not be empty")
        }
        return trimmed
    }
}
