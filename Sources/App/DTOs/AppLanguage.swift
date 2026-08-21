import Vapor

struct AppLanguage: RawRepresentable, Hashable, Sendable {
    static let en = AppLanguage(rawValue: "en")!
    static let ru = AppLanguage(rawValue: "ru")!

    let rawValue: String

    init?(rawValue: String) {
        let normalized = rawValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "_", with: "-")
            .lowercased()

        let pattern = #"^[a-z]{2,3}(?:-[a-z0-9]{2,8})*$"#
        guard normalized.range(of: pattern, options: .regularExpression) != nil else {
            return nil
        }

        self.rawValue = normalized
    }
}

private struct LanguageQuery: Content {
    let lang: String?
}

extension Request {
    func appLanguage() throws -> AppLanguage {
        let query = try self.query.decode(LanguageQuery.self)
        if let raw = query.lang {
            guard let lang = AppLanguage(rawValue: raw) else {
                throw Abort(.badRequest, reason: "Invalid lang. Use a language code such as en, ru, de, or pt-BR")
            }
            return lang
        }
        return .en
    }
}
