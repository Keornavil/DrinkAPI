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
        return ingredient
    }
}
