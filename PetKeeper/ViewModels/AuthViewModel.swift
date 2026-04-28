import Foundation
import AuthenticationServices
import CryptoKit

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let authService = AuthService()

    init() {
        NetworkService.shared.onUnauthorized = { [weak self] in
            Task { @MainActor in
                self?.logout()
            }
        }
    }

    func restoreSession() async {
        guard KeychainService.shared.load() != nil else { return }
        isLoading = true
        do {
            currentUser = try await authService.getCurrentUser()
            isAuthenticated = true
        } catch {
            if let apiError = error as? APIError, apiError.statusCode == 401 {
                KeychainService.shared.delete()
            }
        }
        isLoading = false
    }

    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await authService.login(email: email, password: password)
            KeychainService.shared.save(token: response.token)
            currentUser = response.user
            isAuthenticated = true
        } catch {
            errorMessage = (error as? APIError)?.message ?? "登录失败"
        }
        isLoading = false
    }

    func register(email: String, username: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await authService.register(email: email, username: username, password: password)
            KeychainService.shared.save(token: response.token)
            currentUser = response.user
            isAuthenticated = true
        } catch {
            errorMessage = (error as? APIError)?.message ?? "注册失败"
        }
        isLoading = false
    }

    func handleAppleSignIn(authorization: ASAuthorization) async {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let tokenData = credential.identityToken,
              let tokenString = String(data: tokenData, encoding: .utf8) else { return }

        isLoading = true
        errorMessage = nil

        var fullName: [String: String?]?
        if credential.fullName?.givenName != nil {
            fullName = [
                "givenName": credential.fullName?.givenName,
                "familyName": credential.fullName?.familyName,
            ]
        }

        do {
            let response = try await authService.signInWithApple(identityToken: tokenString, fullName: fullName)
            KeychainService.shared.save(token: response.token)
            currentUser = response.user
            isAuthenticated = true
        } catch {
            errorMessage = (error as? APIError)?.message ?? "Apple 登录失败"
        }
        isLoading = false
    }

    func logout() {
        KeychainService.shared.delete()
        currentUser = nil
        isAuthenticated = false
    }
}
