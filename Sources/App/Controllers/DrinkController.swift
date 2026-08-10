import Fluent
import Vapor

struct DrinkController {
    private enum SearchMode: String {
        case and
        case or
    }

    private struct SearchQuery: Content {
        var ingredient: [String]?
        var ingredients: String?
        var categoryId: UUID?
        var mode: String?
    }

    func get(_ req: Request) async throws -> DrinkResponse {
        let language = try req.appLanguage()

        guard let drinkID = req.parameters.get("drinkID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "Invalid drink ID")
        }

        guard let drink = try await Drink.query(on: req.db)
            .filter(\.$id == drinkID)
            .with(\.$ingredients)
            .first()
        else {
            throw Abort(.notFound, reason: "Drink not found")
        }

        guard let id = drink.id else {
            throw Abort(.internalServerError, reason: "Drink ID missing")
        }

        return DrinkResponse(
            id: id,
            name: drink.localizedName(for: language),
            recipe: drink.localizedRecipe(for: language),
            imageUrl: drink.imageURL,
            categoryId: drink.$category.id,
            ingredients: drink.ingredients.map { $0.localizedName(for: language) }
        )
    }

    func searchByIngredient(_ req: Request) async throws -> [DrinkResponse] {
        let language = try req.appLanguage()
        let query = try req.query.decode(SearchQuery.self)

        let repeatedIngredients = query.ingredient ?? []

        let legacyIngredients = query.ingredients?
            .split(separator: ",")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            ?? []

        let queryIngredients = (repeatedIngredients + legacyIngredients)
            .filter { !$0.isEmpty }
            .map { $0.lowercased() }

        let uniqueIngredients = Array(Set(queryIngredients))
        guard !uniqueIngredients.isEmpty else {
            throw Abort(
                .badRequest,
                reason: "At least one ingredient is required. Use ingredient=apple or ingredient=apple&ingredient=orange"
            )
        }

        let modeRaw = query.mode?.lowercased() ?? SearchMode.or.rawValue
        guard let mode = SearchMode(rawValue: modeRaw) else {
            throw Abort(.badRequest, reason: "Invalid mode. Use mode=or or mode=and")
        }

        var builder = Drink.query(on: req.db)
            .with(\.$ingredients)

        if let categoryId = query.categoryId {
            builder = builder.filter(\.$category.$id == categoryId)
        }

        let drinks = try await builder.all()

        let filteredDrinks = drinks.filter { drink in
            let drinkIngredients = Set(drink.ingredients.map { $0.localizedName(for: language).lowercased() })
            switch mode {
            case .or:
                return uniqueIngredients.contains { drinkIngredients.contains($0) }
            case .and:
                return uniqueIngredients.allSatisfy { drinkIngredients.contains($0) }
            }
        }

        var seen = Set<UUID>()
        let deduplicatedDrinks = filteredDrinks.filter { drink in
            guard let id = drink.id else {
                return false
            }
            return seen.insert(id).inserted
        }

        return deduplicatedDrinks.compactMap { drink in
            guard let id = drink.id else {
                return nil
            }
            return DrinkResponse(
                id: id,
                name: drink.localizedName(for: language),
                recipe: drink.localizedRecipe(for: language),
                imageUrl: drink.imageURL,
                categoryId: drink.$category.id,
                ingredients: drink.ingredients.map { $0.localizedName(for: language) }
            )
        }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func create(_ req: Request) async throws -> DrinkResponse {
        let payload = try req.content.decode(CreateDrinkRequest.self)

        let drink = Drink(
            name: payload.name,
            nameEN: payload.nameEn,
            nameRU: payload.nameRu,
            recipe: payload.recipe,
            recipeEN: payload.recipeEn,
            recipeRU: payload.recipeRu,
            imageURL: payload.imageUrl,
            categoryID: payload.categoryId
        )
        try await drink.create(on: req.db)

        if let ingredientIds = payload.ingredientIds, !ingredientIds.isEmpty {
            let ingredients = try await Ingredient.query(on: req.db)
                .filter(\.$id ~~ ingredientIds)
                .all()
            try await drink.$ingredients.attach(ingredients, on: req.db)
        }

        let language = try req.appLanguage()
        let ingredients = try await drink.$ingredients.query(on: req.db).all()

        guard let id = drink.id else {
            throw Abort(.internalServerError, reason: "Drink ID missing")
        }

        return DrinkResponse(
            id: id,
            name: drink.localizedName(for: language),
            recipe: drink.localizedRecipe(for: language),
            imageUrl: drink.imageURL,
            categoryId: drink.$category.id,
            ingredients: ingredients.map { $0.localizedName(for: language) }
        )
    }
}
