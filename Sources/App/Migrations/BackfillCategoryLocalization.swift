import Fluent

struct BackfillCategoryLocalization: AsyncMigration {
    func prepare(on database: any Database) async throws {
        let categories: [(CategoryKind, String, String)] = [
            (.nonAlcoholic, "Milkshakes", "Молочные коктейли"),
            (.nonAlcoholic, "Smoothies", "Смузи"),
            (.nonAlcoholic, "Lemonades", "Лимонады"),
            (.nonAlcoholic, "Mocktails", "Моктейли"),
            (.nonAlcoholic, "Fruit Teas", "Фруктовые чаи"),
            (.nonAlcoholic, "Coffee Drinks", "Кофейные напитки"),
            (.nonAlcoholic, "Hot Non-Alcoholic Drinks", "Горячие безалкогольные напитки"),
            (.nonAlcoholic, "Cocoa & Hot Chocolate", "Какао и горячий шоколад"),
            (.alcoholic, "Classic Cocktails", "Классические коктейли"),
            (.alcoholic, "Shots", "Шоты"),
            (.alcoholic, "Long Drinks", "Лонг-дринки"),
            (.alcoholic, "Low ABV Cocktails", "Слабоалкогольные коктейли"),
            (.alcoholic, "Hot Alcoholic Drinks", "Горячие алкогольные напитки"),
            (.alcoholic, "Infusions & Tinctures", "Настойки")
        ]

        for (kind, nameEn, nameRu) in categories {
            var category = try await Category.query(on: database)
                .filter(\.$nameEN == nameEn)
                .first()

            if category == nil {
                category = try await Category.query(on: database)
                    .filter(\.$name == nameEn)
                    .first()
            }

            guard let category else {
                continue
            }

            category.name = nameEn
            category.nameEN = nameEn
            category.nameRU = nameRu
            category.kind = kind
            try await category.update(on: database)
        }
    }

    func revert(on database: any Database) async throws {
        _ = database
    }
}
