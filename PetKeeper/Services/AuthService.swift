import Foundation

final class AuthService {
    private let network = NetworkService.shared

    func login(email: String, password: String) async throws -> AuthResponse {
        try await network.request("auth/login", method: .post, body: [
            "email": email,
            "password": password,
        ])
    }

    func register(email: String, username: String, password: String) async throws -> AuthResponse {
        try await network.request("auth/register", method: .post, body: [
            "email": email,
            "username": username,
            "password": password,
        ])
    }

    func signInWithApple(identityToken: String, fullName: [String: String?]?) async throws -> AuthResponse {
        var body: [String: Any] = ["identityToken": identityToken]
        if let fullName { body["fullName"] = fullName }
        return try await network.request("auth/apple", method: .post, body: body)
    }

    func getCurrentUser() async throws -> User {
        try await network.request("auth/me")
    }
}
