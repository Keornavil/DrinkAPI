import Fluent
import Vapor

final class Ingredient: Model, Content {
    static let schema = "ingredients"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String
    
    @OptionalField(key: "name_en")
    var nameEN: String?
    
    @OptionalField(key: "name_ru")
    var nameRU: String?

    @Siblings(through: DrinkIngredient.self, from: \.$ingredient, to: \.$drink)
    var drinks: [Drink]

    @Children(for: \.$ingredient)
    var translations: [IngredientTranslation]

    init() {}

    init(id: UUID? = nil, name: String, nameEN: String? = nil, nameRU: String? = nil) {
        self.id = id
        self.name = name
        self.nameEN = nameEN
        self.nameRU = nameRU
    }

    func localizedName(for language: AppLanguage) -> String {
        let availableTranslations = self.$translations.value ?? []
        if let translation = availableTranslations.first(where: {
            $0.languageCode.caseInsensitiveCompare(language.rawValue) == .orderedSame
        }) {
            return translation.name
        }
        if let english = availableTranslations.first(where: {
            $0.languageCode.caseInsensitiveCompare(AppLanguage.en.rawValue) == .orderedSame
        }) {
            return english.name
        }

        if language == .ru {
            return self.nameRU ?? self.nameEN ?? self.name
        }
        return self.nameEN ?? self.name
    }
}

extension Ingredient: @unchecked Sendable {}
