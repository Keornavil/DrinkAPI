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

    init() {}

    init(id: UUID? = nil, name: String, nameEN: String? = nil, nameRU: String? = nil) {
        self.id = id
        self.name = name
        self.nameEN = nameEN
        self.nameRU = nameRU
    }

    func localizedName(for language: AppLanguage) -> String {
        switch language {
        case .en:
            return self.nameEN ?? self.name
        case .ru:
            return self.nameRU ?? self.nameEN ?? self.name
        }
    }
}

extension Ingredient: @unchecked Sendable {}
