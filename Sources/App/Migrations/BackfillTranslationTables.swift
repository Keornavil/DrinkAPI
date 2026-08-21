import Foundation
import Fluent

struct BackfillTranslationTables: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await createKindTranslation(
            kind: .nonAlcoholic,
            languageCode: "en",
            title: "Non-alcoholic",
            on: database
        )
        try await createKindTranslation(
            kind: .nonAlcoholic,
            languageCode: "ru",
            title: "Безалкогольные",
            on: database
        )
        try await createKindTranslation(
            kind: .alcoholic,
            languageCode: "en",
            title: "Alcoholic",
            on: database
        )
        try await createKindTranslation(
            kind: .alcoholic,
            languageCode: "ru",
            title: "Алкогольные",
            on: database
        )

        for category in try await Category.query(on: database).all() {
            guard let categoryID = category.id else { continue }
            try await createCategoryTranslation(
                categoryID: categoryID,
                languageCode: "en",
                name: category.nameEN ?? category.name,
                on: database
            )
            if let nameRU = category.nameRU {
                try await createCategoryTranslation(
                    categoryID: categoryID,
                    languageCode: "ru",
                    name: nameRU,
                    on: database
                )
            }
        }

        for drink in try await Drink.query(on: database).all() {
            guard let drinkID = drink.id else { continue }
            try await createDrinkTranslation(
                drinkID: drinkID,
                languageCode: "en",
                name: drink.nameEN ?? drink.name,
                recipe: drink.recipeEN ?? drink.recipe,
                on: database
            )
            if drink.nameRU != nil || drink.recipeRU != nil {
                try await createDrinkTranslation(
                    drinkID: drinkID,
                    languageCode: "ru",
                    name: drink.nameRU ?? drink.nameEN ?? drink.name,
                    recipe: drink.recipeRU ?? drink.recipeEN ?? drink.recipe,
                    on: database
                )
            }
        }

        for ingredient in try await Ingredient.query(on: database).all() {
            guard let ingredientID = ingredient.id else { continue }
            try await createIngredientTranslation(
                ingredientID: ingredientID,
                languageCode: "en",
                name: ingredient.nameEN ?? ingredient.name,
                on: database
            )
            if let nameRU = ingredient.nameRU {
                try await createIngredientTranslation(
                    ingredientID: ingredientID,
                    languageCode: "ru",
                    name: nameRU,
                    on: database
                )
            }
        }
    }

    func revert(on database: any Database) async throws {
        try await IngredientTranslation.query(on: database).delete()
        try await DrinkTranslation.query(on: database).delete()
        try await CategoryTranslation.query(on: database).delete()
        try await CategoryKindTranslation.query(on: database).delete()
    }

    private func createKindTranslation(
        kind: CategoryKind,
        languageCode: String,
        title: String,
        on database: any Database
    ) async throws {
        let existing = try await CategoryKindTranslation.query(on: database)
            .filter(\.$kind == kind)
            .filter(\.$languageCode == languageCode)
            .first()
        guard existing == nil else { return }
        try await CategoryKindTranslation(
            kind: kind,
            languageCode: languageCode,
            title: title
        ).create(on: database)
    }

    private func createCategoryTranslation(
        categoryID: UUID,
        languageCode: String,
        name: String,
        on database: any Database
    ) async throws {
        let existing = try await CategoryTranslation.query(on: database)
            .filter(\.$category.$id == categoryID)
            .filter(\.$languageCode == languageCode)
            .first()
        guard existing == nil else { return }
        try await CategoryTranslation(
            categoryID: categoryID,
            languageCode: languageCode,
            name: name
        ).create(on: database)
    }

    private func createDrinkTranslation(
        drinkID: UUID,
        languageCode: String,
        name: String,
        recipe: String,
        on database: any Database
    ) async throws {
        let existing = try await DrinkTranslation.query(on: database)
            .filter(\.$drink.$id == drinkID)
            .filter(\.$languageCode == languageCode)
            .first()
        guard existing == nil else { return }
        try await DrinkTranslation(
            drinkID: drinkID,
            languageCode: languageCode,
            name: name,
            recipe: recipe
        ).create(on: database)
    }

    private func createIngredientTranslation(
        ingredientID: UUID,
        languageCode: String,
        name: String,
        on database: any Database
    ) async throws {
        let existing = try await IngredientTranslation.query(on: database)
            .filter(\.$ingredient.$id == ingredientID)
            .filter(\.$languageCode == languageCode)
            .first()
        guard existing == nil else { return }
        try await IngredientTranslation(
            ingredientID: ingredientID,
            languageCode: languageCode,
            name: name
        ).create(on: database)
    }
}
