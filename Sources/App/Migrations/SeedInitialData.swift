import Fluent

struct SeedInitialData: AsyncMigration {
    func prepare(on database: any Database) async throws {
        let imageURL = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR6pnpSXDQ3gnqlEO6jLHlYyXzqNwHfgZ6VMQ&s"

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

        let ingredientAliases: [String: [String]] = [
            "ice cream": ["iceCream"],
            "vanilla syrup": ["vanillaSyrup"],
            "chocolate syrup": ["chocolateSyrup"],
            "whipped cream": ["whippedCream"],
            "sparkling water": ["sparklingWater"],
            "orange juice": ["orangeJuice"],
            "pineapple juice": ["pineappleJuice"],
            "ginger beer": ["gingerBeer"],
            "black tea": ["blackTea"],
            "green tea": ["greenTea"],
            "berry mix": ["berryMix"],
            "hot water": ["hotWater"],
            "milk foam": ["milkFoam"],
            "caramel syrup": ["caramelSyrup"],
            "cocoa powder": ["cocoaPowder"],
            "dark chocolate": ["darkChocolate"],
            "sugar or sweetener": ["sugarOrSweetener"],
            "white rum": ["whiteRum"],
            "dark rum": ["darkRum"],
            "triple sec": ["tripleSec"],
            "sweet vermouth": ["vermouthSweet"],
            "dry vermouth": ["vermouthDry"],
            "simple syrup": ["simpleSyrup"],
            "soda water": ["sodaWater"],
            "tonic water": ["tonicWater"],
            "lime juice": ["limeJuice"],
            "lemon juice": ["lemonJuice"],
            "coffee liqueur": ["coffeeLiqueur"],
            "irish whiskey": ["irishWhiskey"],
            "brown sugar": ["brownSugar"],
            "red wine": ["redWine"]
        ]

        let ingredients: [(String, String)] = [
            ("milk", "молоко"),
            ("ice cream", "мороженое"),
            ("vanilla syrup", "ванильный сироп"),
            ("chocolate syrup", "шоколадный сироп"),
            ("whipped cream", "взбитые сливки"),
            ("banana", "банан"),
            ("strawberry", "клубника"),
            ("mango", "манго"),
            ("yogurt", "йогурт"),
            ("honey", "мёд"),
            ("ice", "лёд"),
            ("lemon", "лимон"),
            ("lime", "лайм"),
            ("sugar", "сахар"),
            ("sparkling water", "газированная вода"),
            ("stillWater", "вода"),
            ("mint", "мята"),
            ("orange juice", "апельсиновый сок"),
            ("pineapple juice", "ананасовый сок"),
            ("grenadine", "гренадин"),
            ("ginger beer", "имбирное пиво (безалк.)"),
            ("cucumber", "огурец"),
            ("black tea", "чёрный чай"),
            ("green tea", "зелёный чай"),
            ("berry mix", "ягодный микс"),
            ("apple", "яблоко"),
            ("cinnamon", "корица"),
            ("espresso", "эспрессо"),
            ("coffee", "кофе"),
            ("hot water", "горячая вода"),
            ("milk foam", "молочная пенка"),
            ("caramel syrup", "карамельный сироп"),
            ("cocoa powder", "какао-порошок"),
            ("dark chocolate", "тёмный шоколад"),
            ("sugar or sweetener", "сахар или подсластитель"),
            ("vodka", "водка"),
            ("gin", "джин"),
            ("white rum", "белый ром"),
            ("dark rum", "тёмный ром"),
            ("tequila", "текила"),
            ("whiskey", "виски"),
            ("triple sec", "апельсиновый ликёр (triple sec)"),
            ("sweet vermouth", "сладкий вермут"),
            ("dry vermouth", "сухой вермут"),
            ("simple syrup", "сахарный сироп"),
            ("soda water", "содовая"),
            ("tonic water", "тоник"),
            ("cola", "кола"),
            ("lime juice", "сок лайма"),
            ("lemon juice", "лимонный сок"),
            ("salt", "соль"),
            ("coffee liqueur", "кофейный ликёр"),
            ("irish whiskey", "ирландский виски"),
            ("brown sugar", "коричневый сахар"),
            ("butter", "сливочное масло"),
            ("cloves", "гвоздика"),
            ("orange", "апельсин"),
            ("red wine", "красное вино"),
            ("cranberries", "клюква"),
            ("raspberry", "малина"),
            ("ginger", "имбирь"),
            ("chili", "перец чили")
        ]

        struct DrinkSeed {
            let nameEn: String
            let nameRu: String
            let recipeEn: String
            let recipeRu: String
            let categoryEn: String
            let ingredients: [String]
        }

        let drinks: [DrinkSeed] = [
            .init(
                nameEn: "Vanilla Milkshake",
                nameRu: "Ванильный молочный коктейль",
                recipeEn: "Blend milk, ice cream, vanilla syrup and ice until smooth. Top with whipped cream.",
                recipeRu: "Взбейте молоко, мороженое, ванильный сироп и лёд до однородности. Украсьте взбитыми сливками.",
                categoryEn: "Milkshakes",
                ingredients: ["milk", "ice cream", "vanilla syrup", "ice", "whipped cream"]
            ),
            .init(
                nameEn: "Chocolate Milkshake",
                nameRu: "Шоколадный молочный коктейль",
                recipeEn: "Blend milk, ice cream, chocolate syrup and ice. Add whipped cream on top.",
                recipeRu: "Взбейте молоко, мороженое, шоколадный сироп и лёд. Сверху добавьте взбитые сливки.",
                categoryEn: "Milkshakes",
                ingredients: ["milk", "ice cream", "chocolate syrup", "ice", "whipped cream"]
            ),
            .init(
                nameEn: "Strawberry Banana Smoothie",
                nameRu: "Смузи клубника-банан",
                recipeEn: "Blend banana, strawberries, yogurt, honey and ice until smooth.",
                recipeRu: "Взбейте банан, клубнику, йогурт, мёд и лёд до однородности.",
                categoryEn: "Smoothies",
                ingredients: ["banana", "strawberry", "yogurt", "honey", "ice"]
            ),
            .init(
                nameEn: "Mango Smoothie",
                nameRu: "Манговый смузи",
                recipeEn: "Blend mango, yogurt, honey and ice until creamy.",
                recipeRu: "Взбейте манго, йогурт, мёд и лёд до кремовой текстуры.",
                categoryEn: "Smoothies",
                ingredients: ["mango", "yogurt", "honey", "ice"]
            ),
            .init(
                nameEn: "Classic Lemonade",
                nameRu: "Классический лимонад",
                recipeEn: "Mix lemon juice, sugar and still water. Add ice and lemon slices.",
                recipeRu: "Смешайте лимонный сок, сахар и воду. Добавьте лёд и дольки лимона.",
                categoryEn: "Lemonades",
                ingredients: ["lemon", "sugar", "stillWater", "ice"]
            ),
            .init(
                nameEn: "Mint Lime Lemonade",
                nameRu: "Лаймовый лимонад с мятой",
                recipeEn: "Muddle mint with sugar, add lime juice, top with sparkling water and ice.",
                recipeRu: "Разомните мяту с сахаром, добавьте сок лайма, долейте газированную воду и добавьте лёд.",
                categoryEn: "Lemonades",
                ingredients: ["mint", "sugar", "lime juice", "sparkling water", "ice"]
            ),
            .init(
                nameEn: "Virgin Mojito",
                nameRu: "Безалкогольный мохито",
                recipeEn: "Muddle mint with sugar and lime juice, add ice and top with soda water.",
                recipeRu: "Разомните мяту с сахаром и соком лайма, добавьте лёд и долейте содовую.",
                categoryEn: "Mocktails",
                ingredients: ["mint", "sugar", "lime juice", "ice", "soda water"]
            ),
            .init(
                nameEn: "Shirley Temple",
                nameRu: "Ширли Темпл",
                recipeEn: "Fill glass with ice, add ginger beer, a splash of grenadine and a squeeze of lime.",
                recipeRu: "Наполните стакан льдом, добавьте имбирное пиво, немного гренадина и сок лайма.",
                categoryEn: "Mocktails",
                ingredients: ["ice", "ginger beer", "grenadine", "lime juice"]
            ),
            .init(
                nameEn: "Berry Fruit Tea",
                nameRu: "Фруктовый чай с ягодами",
                recipeEn: "Brew black tea, add berry mix, honey and a slice of lemon. Serve hot.",
                recipeRu: "Заварите чёрный чай, добавьте ягодный микс, мёд и дольку лимона. Подавайте горячим.",
                categoryEn: "Fruit Teas",
                ingredients: ["black tea", "berry mix", "honey", "lemon"]
            ),
            .init(
                nameEn: "Apple Cinnamon Tea",
                nameRu: "Чай яблоко-корица",
                recipeEn: "Brew black tea, add apple slices, cinnamon and honey. Steep 3–5 minutes.",
                recipeRu: "Заварите чёрный чай, добавьте яблоко, корицу и мёд. Дайте настояться 3–5 минут.",
                categoryEn: "Fruit Teas",
                ingredients: ["black tea", "apple", "cinnamon", "honey"]
            ),
            .init(
                nameEn: "Cappuccino",
                nameRu: "Капучино",
                recipeEn: "Pull espresso, steam milk and foam it. Combine and finish with milk foam.",
                recipeRu: "Сварите эспрессо, вспеньте молоко. Соедините и завершите молочной пенкой.",
                categoryEn: "Coffee Drinks",
                ingredients: ["espresso", "milk", "milk foam"]
            ),
            .init(
                nameEn: "Caramel Latte",
                nameRu: "Карамельный латте",
                recipeEn: "Add caramel syrup to cup, pour espresso, top with steamed milk and foam.",
                recipeRu: "Добавьте карамельный сироп, влейте эспрессо, долейте горячее молоко и пенку.",
                categoryEn: "Coffee Drinks",
                ingredients: ["caramel syrup", "espresso", "milk", "milk foam"]
            ),
            .init(
                nameEn: "Honey Ginger Tea",
                nameRu: "Чай с мёдом и имбирём",
                recipeEn: "Brew black tea, add ginger slices and honey. Serve hot.",
                recipeRu: "Заварите чёрный чай, добавьте имбирь и мёд. Подавайте горячим.",
                categoryEn: "Hot Non-Alcoholic Drinks",
                ingredients: ["black tea", "ginger", "honey"]
            ),
            .init(
                nameEn: "Spiced Orange Punch (Hot)",
                nameRu: "Горячий пряный апельсиновый пунш",
                recipeEn: "Heat orange juice with cinnamon and cloves, sweeten to taste. Do not boil hard.",
                recipeRu: "Нагрейте апельсиновый сок с корицей и гвоздикой, подсластите по вкусу. Не доводите до бурного кипения.",
                categoryEn: "Hot Non-Alcoholic Drinks",
                ingredients: ["orange juice", "cinnamon", "cloves", "sugar or sweetener"]
            ),
            .init(
                nameEn: "Classic Cocoa",
                nameRu: "Классическое какао",
                recipeEn: "Warm milk, whisk in cocoa powder and sugar. Serve hot.",
                recipeRu: "Подогрейте молоко, вмешайте какао и сахар. Подавайте горячим.",
                categoryEn: "Cocoa & Hot Chocolate",
                ingredients: ["milk", "cocoa powder", "sugar or sweetener"]
            ),
            .init(
                nameEn: "Hot Chocolate",
                nameRu: "Горячий шоколад",
                recipeEn: "Melt dark chocolate in warm milk, stir until smooth. Top with whipped cream if desired.",
                recipeRu: "Растопите тёмный шоколад в горячем молоке и размешайте до однородности. По желанию добавьте сливки.",
                categoryEn: "Cocoa & Hot Chocolate",
                ingredients: ["milk", "dark chocolate", "sugar or sweetener", "whipped cream"]
            ),
            .init(
                nameEn: "Margarita",
                nameRu: "Маргарита",
                recipeEn: "Shake tequila, triple sec and lime juice with ice. Strain into salt-rimmed glass.",
                recipeRu: "Встряхните текилу, апельсиновый ликёр и сок лайма со льдом. Процедите в бокал с соляной каймой.",
                categoryEn: "Classic Cocktails",
                ingredients: ["tequila", "triple sec", "lime juice", "ice", "salt"]
            ),
            .init(
                nameEn: "Martini (Dry)",
                nameRu: "Сухой мартини",
                recipeEn: "Stir gin and dry vermouth with ice. Strain into chilled glass.",
                recipeRu: "Перемешайте джин и сухой вермут со льдом. Процедите в охлаждённый бокал.",
                categoryEn: "Classic Cocktails",
                ingredients: ["gin", "dry vermouth", "ice"]
            ),
            .init(
                nameEn: "B-52 Shot",
                nameRu: "Шот B-52",
                recipeEn: "Layer coffee liqueur, then Irish cream (optional), then triple sec carefully.",
                recipeRu: "Аккуратно слоями налейте кофейный ликёр, затем (опционально) сливочный ликёр, затем апельсиновый ликёр.",
                categoryEn: "Shots",
                ingredients: ["coffee liqueur", "triple sec"]
            ),
            .init(
                nameEn: "Tequila Shot with Lime & Salt",
                nameRu: "Шот текилы с лаймом и солью",
                recipeEn: "Serve chilled tequila with salt and a lime wedge.",
                recipeRu: "Подавайте охлаждённую текилу с солью и долькой лайма.",
                categoryEn: "Shots",
                ingredients: ["tequila", "salt", "lime"]
            ),
            .init(
                nameEn: "Gin & Tonic",
                nameRu: "Джин-тоник",
                recipeEn: "Build over ice: gin, tonic water. Garnish with lime.",
                recipeRu: "Соберите в стакане со льдом: джин и тоник. Украсьте лаймом.",
                categoryEn: "Long Drinks",
                ingredients: ["gin", "tonic water", "ice", "lime"]
            ),
            .init(
                nameEn: "Rum & Cola",
                nameRu: "Ром-кола",
                recipeEn: "Build over ice: rum and cola. Add a squeeze of lime.",
                recipeRu: "Соберите в стакане со льдом: ром и колу. Добавьте сок лайма.",
                categoryEn: "Long Drinks",
                ingredients: ["dark rum", "cola", "ice", "lime juice"]
            ),
            .init(
                nameEn: "Aperol-style Spritz",
                nameRu: "Спритц (в стиле апероля)",
                recipeEn: "Build in glass with ice: low-ABV aperitif-style mix, sparkling water; garnish with orange.",
                recipeRu: "Соберите в бокале со льдом: слабоалкогольный аперитивный микс, газированную воду; украсьте апельсином.",
                categoryEn: "Low ABV Cocktails",
                ingredients: ["sparkling water", "ice", "orange"]
            ),
            .init(
                nameEn: "Vermouth Soda",
                nameRu: "Вермут с содовой",
                recipeEn: "Build over ice: sweet vermouth and soda water. Add orange peel or slice.",
                recipeRu: "Соберите со льдом: сладкий вермут и содовую. Добавьте апельсин.",
                categoryEn: "Low ABV Cocktails",
                ingredients: ["sweet vermouth", "soda water", "ice", "orange"]
            ),
            .init(
                nameEn: "Mulled Wine (Simple)",
                nameRu: "Глинтвейн (простой)",
                recipeEn: "Heat red wine with orange slices, cinnamon and cloves. Sweeten, do not boil hard.",
                recipeRu: "Нагрейте красное вино с апельсином, корицей и гвоздикой. Подсластите, не кипятите сильно.",
                categoryEn: "Hot Alcoholic Drinks",
                ingredients: ["red wine", "orange", "cinnamon", "cloves", "sugar or sweetener"]
            ),
            .init(
                nameEn: "Irish Coffee",
                nameRu: "Ирландский кофе",
                recipeEn: "Add brown sugar to hot coffee, pour Irish whiskey, top with lightly whipped cream.",
                recipeRu: "Добавьте коричневый сахар в горячий кофе, влейте ирландский виски, сверху — слегка взбитые сливки.",
                categoryEn: "Hot Alcoholic Drinks",
                ingredients: ["coffee", "irish whiskey", "brown sugar", "whipped cream"]
            ),
            .init(
                nameEn: "Cranberry Vodka Infusion",
                nameRu: "Клюквенная настойка на водке",
                recipeEn: "Combine cranberries and vodka, steep 3–7 days. Strain carefully.",
                recipeRu: "Смешайте клюкву и водку, настаивайте 3–7 дней. Процедите аккуратно.",
                categoryEn: "Infusions & Tinctures",
                ingredients: ["cranberries", "vodka"]
            ),
            .init(
                nameEn: "Chili Ginger Tincture",
                nameRu: "Настойка с чили и имбирём",
                recipeEn: "Add sliced ginger and a little chili to vodka, steep 1–3 days, then strain carefully.",
                recipeRu: "Добавьте имбирь и немного чили в водку, настаивайте 1–3 дня, затем аккуратно процедите.",
                categoryEn: "Infusions & Tinctures",
                ingredients: ["ginger", "chili", "vodka"]
            )
        ]

        var categoryByName: [String: Category] = [:]
        for (kind, nameEn, nameRu) in categories {
            var existing = try await Category.query(on: database)
                .filter(\.$nameEN == nameEn)
                .first()

            if existing == nil {
                existing = try await Category.query(on: database)
                    .filter(\.$name == nameEn)
                    .first()
            }

            if let existing {
                existing.name = nameEn
                existing.nameEN = nameEn
                existing.nameRU = nameRu
                existing.kind = kind
                try await existing.update(on: database)
                categoryByName[nameEn] = existing
            } else {
                let category = Category(name: nameEn, nameEN: nameEn, nameRU: nameRu, kind: kind)
                try await category.create(on: database)
                categoryByName[nameEn] = category
            }
        }

        var ingredientByName: [String: Ingredient] = [:]
        for (nameEn, nameRu) in ingredients {
            var existing: Ingredient? = nil

            if let found = try await Ingredient.query(on: database)
                .filter(\.$nameEN == nameEn)
                .first() {
                existing = found
            }

            if existing == nil, let aliases = ingredientAliases[nameEn] {
                for alias in aliases {
                    if let found = try await Ingredient.query(on: database)
                        .filter(\.$nameEN == alias)
                        .first() {
                        existing = found
                        break
                    }
                    if let found = try await Ingredient.query(on: database)
                        .filter(\.$name == alias)
                        .first() {
                        existing = found
                        break
                    }
                }
            }

            if let existing {
                existing.name = nameEn
                existing.nameEN = nameEn
                existing.nameRU = nameRu
                try await existing.update(on: database)
                ingredientByName[nameEn] = existing
            } else {
                let ingredient = Ingredient(name: nameEn, nameEN: nameEn, nameRU: nameRu)
                try await ingredient.create(on: database)
                ingredientByName[nameEn] = ingredient
            }
        }

        for drink in drinks {
            let existing = try await Drink.query(on: database)
                .filter(\.$nameEN == drink.nameEn)
                .first()
            if existing != nil {
                continue
            }

            guard let category = categoryByName[drink.categoryEn], let categoryID = category.id else {
                continue
            }

            let newDrink = Drink(
                name: drink.nameEn,
                nameEN: drink.nameEn,
                nameRU: drink.nameRu,
                recipe: drink.recipeEn,
                recipeEN: drink.recipeEn,
                recipeRU: drink.recipeRu,
                imageURL: imageURL,
                categoryID: categoryID
            )
            try await newDrink.create(on: database)

            let ingredientModels = drink.ingredients.compactMap { ingredientByName[$0] }
            if !ingredientModels.isEmpty {
                try await newDrink.$ingredients.attach(ingredientModels, on: database)
            }
        }
    }

    func revert(on database: any Database) async throws {
        let drinkNames = [
            "Vanilla Milkshake",
            "Chocolate Milkshake",
            "Strawberry Banana Smoothie",
            "Mango Smoothie",
            "Classic Lemonade",
            "Mint Lime Lemonade",
            "Virgin Mojito",
            "Shirley Temple",
            "Berry Fruit Tea",
            "Apple Cinnamon Tea",
            "Cappuccino",
            "Caramel Latte",
            "Honey Ginger Tea",
            "Spiced Orange Punch (Hot)",
            "Classic Cocoa",
            "Hot Chocolate",
            "Margarita",
            "Martini (Dry)",
            "B-52 Shot",
            "Tequila Shot with Lime & Salt",
            "Gin & Tonic",
            "Rum & Cola",
            "Aperol-style Spritz",
            "Vermouth Soda",
            "Mulled Wine (Simple)",
            "Irish Coffee",
            "Cranberry Vodka Infusion",
            "Chili Ginger Tincture"
        ]

        let categoryNames = [
            "Milkshakes",
            "Smoothies",
            "Lemonades",
            "Mocktails",
            "Fruit Teas",
            "Coffee Drinks",
            "Hot Non-Alcoholic Drinks",
            "Cocoa & Hot Chocolate",
            "Classic Cocktails",
            "Shots",
            "Long Drinks",
            "Low ABV Cocktails",
            "Hot Alcoholic Drinks",
            "Infusions & Tinctures"
        ]

        let ingredientNames = [
            "milk", "ice cream", "vanilla syrup", "chocolate syrup", "whipped cream",
            "banana", "strawberry", "mango", "yogurt", "honey", "ice",
            "lemon", "lime", "sugar", "sparkling water", "stillWater", "mint",
            "orange juice", "pineapple juice", "grenadine", "ginger beer", "cucumber",
            "black tea", "green tea", "berry mix", "apple", "cinnamon",
            "espresso", "coffee", "hot water", "milk foam", "caramel syrup",
            "cocoa powder", "dark chocolate", "sugar or sweetener",
            "vodka", "gin", "white rum", "dark rum", "tequila", "whiskey", "triple sec",
            "sweet vermouth", "dry vermouth", "simple syrup", "soda water", "tonic water", "cola",
            "lime juice", "lemon juice", "salt",
            "coffee liqueur", "irish whiskey", "brown sugar", "butter", "cloves", "orange", "red wine",
            "cranberries", "raspberry", "ginger", "chili",
            "iceCream", "vanillaSyrup", "chocolateSyrup", "whippedCream",
            "sparklingWater", "orangeJuice", "pineappleJuice", "gingerBeer",
            "blackTea", "greenTea", "berryMix", "hotWater", "milkFoam", "caramelSyrup",
            "cocoaPowder", "darkChocolate", "sugarOrSweetener", "whiteRum", "darkRum",
            "tripleSec", "vermouthSweet", "vermouthDry", "simpleSyrup", "sodaWater",
            "tonicWater", "limeJuice", "lemonJuice", "coffeeLiqueur", "irishWhiskey",
            "brownSugar", "redWine"
        ]

        _ = try await Drink.query(on: database)
            .filter(\.$nameEN ~~ drinkNames)
            .delete()

        _ = try await Category.query(on: database)
            .filter(\.$nameEN ~~ categoryNames)
            .delete()

        _ = try await Ingredient.query(on: database)
            .filter(\.$nameEN ~~ ingredientNames)
            .delete()
    }
}
