import SwiftUI
import AuthenticationServices

struct WelcomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showLogin = false
    @State private var showRegister = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                Spacer()

                VStack(spacing: 12) {
                    Image(systemName: "leaf")
                        .font(.system(size: 64))
                        .foregroundStyle(.forest)

                    Text("自然不语")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.forest)

                    Text("异宠爱好者的养护伙伴")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 16) {
                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.fullName, .email]
                    } onCompletion: { result in
                        switch result {
                        case .success(let auth):
                            Task { await authViewModel.handleAppleSignIn(authorization: auth) }
                        case .failure:
                            authViewModel.errorMessage = "Apple 登录已取消"
                        }
                    }
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    Button {
                        showLogin = true
                    } label: {
                        Text("邮箱登录")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .foregroundStyle(.forest)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.forest, lineWidth: 1.5)
                            )
                    }

                    Button {
                        showRegister = true
                    } label: {
                        Text("注册新账号")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 32)

                Spacer()
            }
            .navigationDestination(isPresented: $showLogin) {
                LoginView()
            }
            .navigationDestination(isPresented: $showRegister) {
                RegisterView()
            }
        }
    }
}
