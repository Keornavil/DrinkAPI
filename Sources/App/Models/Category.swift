import Fluent
import Vapor

enum CategoryKind: String, Codable {
    case nonAlcoholic
    case alcoholic
}

final class Category: Model, Content {
    static let schema = "categories"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String
    
    @OptionalField(key: "name_en")
    var nameEN: String?
    
    @OptionalField(key: "name_ru")
    var nameRU: String?

    @Field(key: "kind")
    var kind: CategoryKind

    @Children(for: \.$category)
    var drinks: [Drink]

    @Children(for: \.$category)
    var translations: [CategoryTranslation]

    init() {}

    init(
        id: UUID? = nil,
        name: String,
        nameEN: String? = nil,
        nameRU: String? = nil,
        kind: CategoryKind
    ) {
        self.id = id
        self.name = name
        self.nameEN = nameEN
        self.nameRU = nameRU
        self.kind = kind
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

extension Category: @unchecked Sendable {}
