import Fluent
import Vapor

struct CategoryController {
    private struct CategoryListQuery: Content {
        let kind: String?
    }

    func list(_ req: Request) async throws -> [CategoryResponse] {
        let language = try req.appLanguage()
        let query = try req.query.decode(CategoryListQuery.self)

        var builder = Category.query(on: req.db)
        if let rawKind = query.kind?.lowercased() {
            let kind: CategoryKind?
            switch rawKind {
            case "nonalcoholic":
                kind = .nonAlcoholic
            case "alcoholic":
                kind = .alcoholic
            default:
                kind = nil
            }

            guard let kind else {
                throw Abort(.badRequest, reason: "Invalid kind. Use kind=nonAlcoholic or kind=alcoholic")
            }
            builder = builder.filter(\.$kind == kind)
        }

        let categories = try await builder.all()

        return categories
            .compactMap { category in
                guard let id = category.id else { return nil }
                return CategoryResponse(id: id, name: category.localizedName(for: language), kind: category.kind)
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func grouped(_ req: Request) async throws -> CategoryGroupedResponse {
        let language = try req.appLanguage()
        let categories = try await Category.query(on: req.db).all()

        let responses = categories.compactMap { category -> CategoryResponse? in
            guard let id = category.id else { return nil }
            return CategoryResponse(id: id, name: category.localizedName(for: language), kind: category.kind)
        }

        let nonAlcoholic = responses
            .filter { $0.kind == .nonAlcoholic }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        let alcoholic = responses
            .filter { $0.kind == .alcoholic }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

        let sections = [
            CategoryGroupedResponse.Section(
                title: language == .ru ? "Безалкогольные" : "Non-alcoholic",
                kind: .nonAlcoholic,
                categories: nonAlcoholic
            ),
            CategoryGroupedResponse.Section(
                title: language == .ru ? "Алкогольные" : "Alcoholic",
                kind: .alcoholic,
                categories: alcoholic
            )
        ]

        return CategoryGroupedResponse(sections: sections)
    }

    func drinks(_ req: Request) async throws -> [DrinkResponse] {
        let language = try req.appLanguage()

        guard let categoryID = req.parameters.get("categoryID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "Invalid category ID")
        }

        let drinks = try await Drink.query(on: req.db)
            .filter(\.$category.$id == categoryID)
            .with(\.$ingredients)
            .all()

        return drinks.compactMap { drink in
            guard let id = drink.id else { return nil }
            let ingredientNames = drink.ingredients.map { $0.localizedName(for: language) }
            return DrinkResponse(
                id: id,
                name: drink.localizedName(for: language),
                recipe: drink.localizedRecipe(for: language),
                imageUrl: drink.imageURL,
                categoryId: drink.$category.id,
                ingredients: ingredientNames
            )
        }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func create(_ req: Request) async throws -> CategoryResponse {
        let payload = try req.content.decode(CreateCategoryRequest.self)
        guard let kind = CategoryKind(rawValue: payload.kind) else {
            throw Abort(.badRequest, reason: "Invalid kind. Use nonAlcoholic or alcoholic")
        }

        let category = Category(
            name: payload.name,
            nameEN: payload.nameEn,
            nameRU: payload.nameRu,
            kind: kind
        )
        try await category.create(on: req.db)

        let language = try req.appLanguage()
        guard let id = category.id else {
            throw Abort(.internalServerError, reason: "Category ID missing")
        }
        return CategoryResponse(id: id, name: category.localizedName(for: language), kind: category.kind)
    }
}
