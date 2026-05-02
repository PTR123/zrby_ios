import Foundation

struct User: Codable, Identifiable, Hashable {
    let id: String
    let email: String?
    let username: String
    let avatar: String?
    let role: String?
    let createdAt: String?

    var isAdmin: Bool { role == "admin" }
}

struct AuthResponse: Codable {
    let user: User
    let token: String
}
