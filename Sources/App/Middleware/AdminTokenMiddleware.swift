import Vapor

struct AdminTokenMiddleware: AsyncMiddleware {
    func respond(to request: Request, chainingTo next: any AsyncResponder) async throws -> Response {
        guard let expected = Environment.get("ADMIN_TOKEN"), !expected.isEmpty else {
            throw Abort(.internalServerError, reason: "ADMIN_TOKEN is not configured")
        }

        let provided = request.headers.first(name: "X-Admin-Token") ?? ""
        guard provided == expected else {
            throw Abort(.unauthorized, reason: "Invalid admin token")
        }

        return try await next.respond(to: request)
    }
}
