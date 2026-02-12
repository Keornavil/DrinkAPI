import Vapor

struct DrinkResponse: Content {
    let id: UUID
    let name: String
    let recipe: String
    let imageUrl: String
    let categoryId: UUID
    let ingredients: [String]
}
