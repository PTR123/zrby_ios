import SwiftUI
import AuthenticationServices

struct WelcomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showLogin = false
    @State private var showRegister = false
    @State private var isAnimating = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.forestLight, Color.cream, Color.forestLight.opacity(0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()

                    // Logo section with animation
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.forest.opacity(0.1))
                                .frame(width: 120, height: 120)
                                .scaleEffect(isAnimating ? 1.1 : 1.0)
                                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isAnimating)

                            Image(systemName: "leaf")
                                .font(.system(size: 48, weight: .medium))
                                .foregroundStyle(Color.forest)
                                .rotationEffect(.degrees(isAnimating ? 5 : -5))
                                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isAnimating)
                        }

                        Text("自然不语")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.forest)

                        Text("异宠爱好者的养护伙伴")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.bottom, 60)

                    // Auth buttons section
                    VStack(spacing: 16) {
                        // Apple Sign In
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
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        // Email login button
                        Button {
                            withAnimation(.spring(response: 0.3)) { showLogin = true }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "envelope")
                                    .font(.system(size: 16, weight: .medium))
                                Text("邮箱登录")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .foregroundStyle(Color.forest)
                            .background(Color.forestLight)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.forest.opacity(0.3), lineWidth: 1)
                            )
                        }

                        // Register button
                        Button {
                            withAnimation(.spring(response: 0.3)) { showRegister = true }
                        } label: {
                            Text("注册新账号")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color.forest.opacity(0.8))
                        }
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 32)

                    Spacer()
                    Spacer()
                }
            }
            .navigationDestination(isPresented: $showLogin) {
                LoginView()
            }
            .navigationDestination(isPresented: $showRegister) {
                RegisterView()
            }
            .task { isAnimating = true }
        }
    }
}
