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
        switch language {
        case .en:
            return self.nameEN ?? self.name
        case .ru:
            return self.nameRU ?? self.nameEN ?? self.name
        }
    }
}

extension Category: @unchecked Sendable {}
