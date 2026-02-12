import Vapor

enum AppLanguage: String {
    case en
    case ru
}

private struct LanguageQuery: Content {
    let lang: String?
}

extension Request {
    func appLanguage() throws -> AppLanguage {
        let query = try self.query.decode(LanguageQuery.self)
        if let raw = query.lang?.lowercased() {
            guard let lang = AppLanguage(rawValue: raw) else {
                throw Abort(.badRequest, reason: "Invalid lang. Use lang=en or lang=ru")
            }
            return lang
        }
        return .en
    }
}
