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

        let categories = try await builder
            .with(\.$translations)
            .all()

        return categories
            .compactMap { category in
                guard let id = category.id else { return nil }
                return CategoryResponse(id: id, name: category.localizedName(for: language), kind: category.kind)
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func grouped(_ req: Request) async throws -> CategoryGroupedResponse {
        let language = try req.appLanguage()
        let categories = try await Category.query(on: req.db)
            .with(\.$translations)
            .all()
        let kindTranslations = try await CategoryKindTranslation.query(on: req.db).all()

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
                title: localizedTitle(
                    for: .nonAlcoholic,
                    language: language,
                    translations: kindTranslations
                ),
                kind: .nonAlcoholic,
                categories: nonAlcoholic
            ),
            CategoryGroupedResponse.Section(
                title: localizedTitle(
                    for: .alcoholic,
                    language: language,
                    translations: kindTranslations
                ),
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
            .with(\.$translations)
            .with(\.$ingredients)
            .all()
        try await TranslationLoader.loadIngredientTranslations(for: drinks, on: req.db)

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
        guard let id = category.id else {
            throw Abort(.internalServerError, reason: "Category ID missing")
        }

        let translations = makeTranslations(for: payload, categoryID: id)
        try await translations.create(on: req.db)

        let language = try req.appLanguage()
        guard let savedCategory = try await Category.query(on: req.db)
            .filter(\.$id == id)
            .with(\.$translations)
            .first()
        else {
            throw Abort(.internalServerError, reason: "Created category could not be loaded")
        }
        return CategoryResponse(
            id: id,
            name: savedCategory.localizedName(for: language),
            kind: savedCategory.kind
        )
    }

    private func localizedTitle(
        for kind: CategoryKind,
        language: AppLanguage,
        translations: [CategoryKindTranslation]
    ) -> String {
        let matchingKind = translations.filter { $0.kind == kind }
        return matchingKind.first {
            $0.languageCode.caseInsensitiveCompare(language.rawValue) == .orderedSame
        }?.title ?? matchingKind.first {
            $0.languageCode.caseInsensitiveCompare(AppLanguage.en.rawValue) == .orderedSame
        }?.title ?? (kind == .nonAlcoholic ? "Non-alcoholic" : "Alcoholic")
    }

    private func makeTranslations(
        for payload: CreateCategoryRequest,
        categoryID: UUID
    ) -> [CategoryTranslation] {
        var translations = [
            CategoryTranslation(
                categoryID: categoryID,
                languageCode: AppLanguage.en.rawValue,
                name: payload.nameEn ?? payload.name
            )
        ]
        if let russianName = payload.nameRu {
            translations.append(
                CategoryTranslation(
                    categoryID: categoryID,
                    languageCode: AppLanguage.ru.rawValue,
                    name: russianName
                )
            )
        }
        return translations
    }
}
