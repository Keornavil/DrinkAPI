@testable import DrinkAPI
import Testing
import Vapor
import VaporTesting

@Suite("DrinkAPI Tests", .serialized)
struct DrinkAPITests {
    private struct CategoryResponse: Decodable {
        let id: UUID
        let name: String
        let kind: CategoryKind
    }

    private struct Fixture {
        let cocktailsID: UUID
        let mocktailsID: UUID
        let mojitoID: UUID
        let virginMojitoID: UUID
    }

    private func withApp(_ test: (Application) async throws -> Void) async throws {
        guard Environment.get("DATABASE_URL") != nil else {
            return
        }

        let app = try await Application.make(.testing)
        do {
            try await configure(app)
            try await test(app)
        } catch {
            try? await app.asyncShutdown()
            throw error
        }
        try await app.asyncShutdown()
    }

    private func resetDatabase(_ app: Application) async throws {
        try await DrinkIngredient.query(on: app.db).delete()
        try await Drink.query(on: app.db).delete()
        try await Ingredient.query(on: app.db).delete()
        try await Category.query(on: app.db).delete()
    }

    private func seedFixture(_ app: Application) async throws -> Fixture {
        let cocktails = Category(
            name: "Cocktails",
            nameEN: "Cocktails",
            nameRU: "Коктейли",
            kind: .alcoholic
        )
        try await cocktails.create(on: app.db)

        let mocktails = Category(
            name: "Mocktails",
            nameEN: "Mocktails",
            nameRU: "Безалкогольные",
            kind: .nonAlcoholic
        )
        try await mocktails.create(on: app.db)

        let mint = Ingredient(name: "mint", nameEN: "mint", nameRU: "мята")
        let lime = Ingredient(name: "lime", nameEN: "lime", nameRU: "лайм")
        let rum = Ingredient(name: "rum", nameEN: "rum", nameRU: "ром")
        let soda = Ingredient(name: "soda", nameEN: "soda", nameRU: "содовая")
        try await mint.create(on: app.db)
        try await lime.create(on: app.db)
        try await rum.create(on: app.db)
        try await soda.create(on: app.db)

        let mojito = Drink(
            name: "Mojito",
            nameEN: "Mojito",
            nameRU: "Мохито",
            recipe: "Mix rum, lime and mint",
            recipeEN: "Mix rum, lime and mint",
            recipeRU: "Смешайте ром, лайм и мяту",
            imageURL: "https://example.com/mojito.jpg",
            categoryID: try #require(cocktails.id)
        )
        try await mojito.create(on: app.db)
        try await mojito.$ingredients.attach([mint, lime, rum], on: app.db)

        let virginMojito = Drink(
            name: "Virgin Mojito",
            nameEN: "Virgin Mojito",
            nameRU: "Вирджин Мохито",
            recipe: "Mix soda, lime and mint",
            recipeEN: "Mix soda, lime and mint",
            recipeRU: "Смешайте содовую, лайм и мяту",
            imageURL: "https://example.com/virgin-mojito.jpg",
            categoryID: try #require(mocktails.id)
        )
        try await virginMojito.create(on: app.db)
        try await virginMojito.$ingredients.attach([mint, lime, soda], on: app.db)

        let cocktailsID = try #require(cocktails.id)
        let mocktailsID = try #require(mocktails.id)
        let mojitoID = try #require(mojito.id)
        let virginMojitoID = try #require(virginMojito.id)

        try await [
            CategoryTranslation(
                categoryID: cocktailsID,
                languageCode: "de",
                name: "Cocktails DE"
            ),
            CategoryTranslation(
                categoryID: mocktailsID,
                languageCode: "de",
                name: "Alkoholfreie Cocktails"
            )
        ].create(on: app.db)

        let ingredientTranslations = [
            (mint, "Minze"),
            (lime, "Limette"),
            (rum, "Rum"),
            (soda, "Sodawasser")
        ].compactMap { ingredient, name -> IngredientTranslation? in
            guard let ingredientID = ingredient.id else { return nil }
            return IngredientTranslation(
                ingredientID: ingredientID,
                languageCode: "de",
                name: name
            )
        }
        try await ingredientTranslations.create(on: app.db)

        try await [
            DrinkTranslation(
                drinkID: mojitoID,
                languageCode: "de",
                name: "Mojito DE",
                recipe: "Rum, Limette und Minze mischen"
            ),
            DrinkTranslation(
                drinkID: virginMojitoID,
                languageCode: "de",
                name: "Virgin Mojito DE",
                recipe: "Sodawasser, Limette und Minze mischen"
            )
        ].create(on: app.db)

        return Fixture(
            cocktailsID: cocktailsID,
            mocktailsID: mocktailsID,
            mojitoID: mojitoID,
            virginMojitoID: virginMojitoID
        )
    }

    @Test("Root route returns running status")
    func rootRoute() async throws {
        try await withApp { app in
            try await resetDatabase(app)

            try await app.testing().test(.GET, "", afterResponse: { res async throws in
                #expect(res.status == .ok)
                #expect(res.body.string == "DrinkAPI is running")
            })
        }
    }

    @Test("Categories route returns sorted categories in EN")
    func categoriesRouteEN() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "categories?lang=en", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let categories = try res.content.decode([CategoryResponse].self)
                #expect(categories.map(\.name) == ["Cocktails", "Mocktails"])
                #expect(Swift.Set(categories.map(\.kind)) == Swift.Set([.alcoholic, .nonAlcoholic]))
            })
        }
    }
    
    @Test("Categories route returns sorted categories in RU")
    func categoriesRouteRU() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "categories?lang=ru", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let categories = try res.content.decode([CategoryResponse].self)
                #expect(categories.map(\.name) == ["Безалкогольные", "Коктейли"])
                #expect(Swift.Set(categories.map(\.kind)) == Swift.Set([.alcoholic, .nonAlcoholic]))
            })
        }
    }

    @Test("Categories route reads an additional language from translation rows")
    func categoriesRouteDE() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "categories?lang=de", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let categories = try res.content.decode([CategoryResponse].self)
                #expect(categories.map(\.name) == ["Alkoholfreie Cocktails", "Cocktails DE"])
            })
        }
    }

    @Test("Categories route filters non-alcoholic categories")
    func categoriesRouteFiltersNonAlcoholic() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "categories?lang=ru&kind=nonAlcoholic", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let categories = try res.content.decode([CategoryResponse].self)
                #expect(categories.map(\.name) == ["Безалкогольные"])
                #expect(categories.allSatisfy { $0.kind == .nonAlcoholic })
            })
        }
    }

    @Test("Categories grouped endpoint returns two sections")
    func categoriesGrouped() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "categories/grouped?lang=ru", afterResponse: { res async throws in
                #expect(res.status == .ok)

                struct Grouped: Decodable {
                    struct Section: Decodable {
                        let title: String
                        let kind: CategoryKind
                        let categories: [CategoryResponse]
                    }

                    let sections: [Section]
                }

                let grouped = try res.content.decode(Grouped.self)
                #expect(grouped.sections.count == 2)

                let titles = grouped.sections.map(\.title)
                #expect(titles == ["Безалкогольные", "Алкогольные"])

                let nonAlcoholic = grouped.sections.first { $0.kind == .nonAlcoholic }
                let alcoholic = grouped.sections.first { $0.kind == .alcoholic }

                #expect(nonAlcoholic?.categories.map(\.name) == ["Безалкогольные"])
                #expect(alcoholic?.categories.map(\.name) == ["Коктейли"])
            })
        }
    }

    @Test("Category drinks route returns drinks for provided category")
    func categoryDrinksRoute() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            let fixture = try await seedFixture(app)

            try await app.testing().test(.GET, "categories/\(fixture.cocktailsID)/drinks?lang=ru", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let drinks = try res.content.decode([DrinkResponse].self)
                #expect(drinks.count == 1)
                #expect(drinks.first?.id == fixture.mojitoID)
                #expect(drinks.first?.name == "Мохито")
                #expect(Set(drinks.first?.ingredients ?? []) == Set(["мята", "лайм", "ром"]))
            })
        }
    }

    @Test("Category drinks route returns 400 for invalid category UUID")
    func categoryDrinksInvalidID() async throws {
        try await withApp { app in
            try await resetDatabase(app)

            try await app.testing().test(.GET, "categories/not-a-uuid/drinks", afterResponse: { res async throws in
                #expect(res.status == .badRequest)
            })
        }
    }

    @Test("Drink by ID route returns drink payload")
    func drinkByIDRoute() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            let fixture = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/\(fixture.virginMojitoID)?lang=ru", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let drink = try res.content.decode(DrinkResponse.self)
                #expect(drink.id == fixture.virginMojitoID)
                #expect(drink.name == "Вирджин Мохито")
                #expect(drink.categoryId == fixture.mocktailsID)
                #expect(Set(drink.ingredients) == Set(["мята", "лайм", "содовая"]))
            })
        }
    }

    @Test("Drink route localizes drink and ingredients in an additional language")
    func drinkByIDRouteDE() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            let fixture = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/\(fixture.mojitoID)?lang=de", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let drink = try res.content.decode(DrinkResponse.self)
                #expect(drink.name == "Mojito DE")
                #expect(drink.recipe == "Rum, Limette und Minze mischen")
                #expect(Set(drink.ingredients) == Set(["Minze", "Limette", "Rum"]))
            })
        }
    }

    @Test("Missing translation falls back to English")
    func drinkByIDFallsBackToEnglish() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            let fixture = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/\(fixture.mojitoID)?lang=fr", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let drink = try res.content.decode(DrinkResponse.self)
                #expect(drink.name == "Mojito")
                #expect(drink.recipe == "Mix rum, lime and mint")
                #expect(Set(drink.ingredients) == Set(["mint", "lime", "rum"]))
            })
        }
    }

    @Test("Drink by ID route returns 404 for missing drink")
    func drinkByIDNotFound() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/\(UUID())", afterResponse: { res async throws in
                #expect(res.status == .notFound)
            })
        }
    }

    @Test("Drink search supports OR mode and legacy ingredients parameter in EN")
    func searchDrinksLegacyOrEN() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/search?lang=en&ingredients=rum,soda&mode=or", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let drinks = try res.content.decode([DrinkResponse].self)
                #expect(drinks.count == 2)
            })
        }
    }

    @Test("Drink search supports repeated ingredient and AND mode in RU")
    func searchDrinksRepeatedAndRU() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            let fixture = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/search?lang=ru&ingredient=ром&ingredient=лайм&mode=and", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let drinks = try res.content.decode([DrinkResponse].self)
                #expect(drinks.map(\.id) == [fixture.mojitoID])
                #expect(drinks.first?.name == "Мохито")
            })
        }
    }

    @Test("Drink search is language-specific")
    func searchLanguageSpecific() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/search?lang=ru&ingredient=rum", afterResponse: { res async throws in
                #expect(res.status == .ok)
                let drinks = try res.content.decode([DrinkResponse].self)
                #expect(drinks.isEmpty)
            })
        }
    }

    @Test("Drink search can be scoped to category")
    func searchDrinksByCategory() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            let fixture = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/search?lang=ru&ingredient=мята&categoryId=\(fixture.mocktailsID)", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let drinks = try res.content.decode([DrinkResponse].self)
                #expect(drinks.map(\.id) == [fixture.virginMojitoID])
                #expect(drinks.first?.categoryId == fixture.mocktailsID)
            })
        }
    }

    @Test("Drink search supports unified query by drink name")
    func searchDrinksByQueryName() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            let fixture = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/search?lang=ru&q=мохито", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let drinks = try res.content.decode([DrinkResponse].self)
                #expect(Set(drinks.map(\.id)) == Set([fixture.mojitoID, fixture.virginMojitoID]))
            })
        }
    }

    @Test("Drink search supports unified query by ingredient")
    func searchDrinksByQueryIngredient() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/search?lang=ru&q=ром", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let drinks = try res.content.decode([DrinkResponse].self)
                #expect(drinks.map(\.name) == ["Мохито"])
            })
        }
    }

    @Test("Drink search supports unified query scoped to category")
    func searchDrinksByQueryAndCategory() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            let fixture = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/search?lang=ru&q=мохито&categoryId=\(fixture.mocktailsID)", afterResponse: { res async throws in
                #expect(res.status == .ok)

                let drinks = try res.content.decode([DrinkResponse].self)
                #expect(drinks.map(\.id) == [fixture.virginMojitoID])
                #expect(drinks.first?.categoryId == fixture.mocktailsID)
            })
        }
    }

    @Test("Drink search returns 400 when ingredients are missing")
    func searchDrinksMissingIngredients() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/search", afterResponse: { res async throws in
                #expect(res.status == .badRequest)
            })
        }
    }

    @Test("Drink search returns 400 for invalid mode")
    func searchDrinksInvalidMode() async throws {
        try await withApp { app in
            try await resetDatabase(app)
            _ = try await seedFixture(app)

            try await app.testing().test(.GET, "drinks/search?ingredient=mint&mode=xor", afterResponse: { res async throws in
                #expect(res.status == .badRequest)
            })
        }
    }

    @Test("Language codes are normalized and validated without a fixed language list")
    func languageCodeValidation() throws {
        #expect(AppLanguage(rawValue: "DE")?.rawValue == "de")
        #expect(AppLanguage(rawValue: "pt_BR")?.rawValue == "pt-br")
        #expect(AppLanguage(rawValue: "???") == nil)
    }

    @Test("Model localization uses requested translation and English fallback")
    func modelTranslationAndFallback() throws {
        let categoryID = UUID()
        let drink = Drink(
            name: "Legacy name",
            recipe: "Legacy recipe",
            imageURL: "https://example.com/drink.jpg",
            categoryID: categoryID
        )
        drink.$translations.value = [
            DrinkTranslation(
                drinkID: UUID(),
                languageCode: "en",
                name: "English name",
                recipe: "English recipe"
            ),
            DrinkTranslation(
                drinkID: UUID(),
                languageCode: "de",
                name: "Deutscher Name",
                recipe: "Deutsches Rezept"
            )
        ]

        let german = try #require(AppLanguage(rawValue: "de"))
        let french = try #require(AppLanguage(rawValue: "fr"))
        #expect(drink.localizedName(for: german) == "Deutscher Name")
        #expect(drink.localizedRecipe(for: german) == "Deutsches Rezept")
        #expect(drink.localizedName(for: french) == "English name")
        #expect(drink.localizedRecipe(for: french) == "English recipe")
    }
}
