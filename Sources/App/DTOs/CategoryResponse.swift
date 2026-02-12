import Vapor

struct CategoryResponse: Content {
    let id: UUID
    let name: String
    let kind: CategoryKind
}

struct CategoryGroupedResponse: Content {
    struct Section: Content {
        let title: String
        let kind: CategoryKind
        let categories: [CategoryResponse]
    }

    let sections: [Section]
}
