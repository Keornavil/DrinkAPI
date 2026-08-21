import Fluent
import Vapor

struct IngredientController {
    func create(_ req: Request) async throws -> Ingredient {
        let payload = try req.content.decode(CreateIngredientRequest.self)

        let ingredient = Ingredient(
            name: payload.name,
            nameEN: payload.nameEn,
            nameRU: payload.nameRu
        )
        try await ingredient.create(on: req.db)

        guard let ingredientID = ingredient.id else {
            throw Abort(.internalServerError, reason: "Ingredient ID missing")
        }

        var translations = [
            IngredientTranslation(
                ingredientID: ingredientID,
                languageCode: AppLanguage.en.rawValue,
                name: payload.nameEn ?? payload.name
            )
        ]
        if let russianName = payload.nameRu {
            translations.append(
                IngredientTranslation(
                    ingredientID: ingredientID,
                    languageCode: AppLanguage.ru.rawValue,
                    name: russianName
                )
            )
        }
        try await translations.create(on: req.db)

        return ingredient
    }
}
