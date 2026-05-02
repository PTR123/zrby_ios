import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @FocusState private var focusedField: Field?

    enum Field { case email, password }

    private var isValid: Bool {
        email.isValidEmail && password.isValidPassword
    }

    var body: some View {
        ZStack {
            Color.forestLight.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "envelope.open")
                            .font(.system(size: 40))
                            .foregroundStyle(Color.forest)

                        Text("欢迎回来")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(Color.forest)

                        Text("登录您的账号")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)

                    // Form
                    VStack(spacing: 16) {
                        // Email field
                        VStack(alignment: .leading, spacing: 6) {
                            Text("邮箱")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            HStack(spacing: 12) {
                                Image(systemName: "envelope")
                                    .foregroundStyle(focusedField == .email ? Color.forest : .secondary)

                                TextField("请输入邮箱", text: $email)
                                    .textInputAutocapitalization(.never)
                                    .keyboardType(.emailAddress)
                                    .autocorrectionDisabled()
                                    .focused($focusedField, equals: .email)
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(focusedField == .email ? Color.forest : Color.clear, lineWidth: 2)
                            )

                            if !email.isEmpty && !email.isValidEmail {
                                Text("请输入有效的邮箱地址")
                                    .font(.caption2)
                                    .foregroundStyle(Color.terracotta)
                            }
                        }

                        // Password field
                        VStack(alignment: .leading, spacing: 6) {
                            Text("密码")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            HStack(spacing: 12) {
                                Image(systemName: "lock")
                                    .foregroundStyle(focusedField == .password ? Color.forest : .secondary)

                                SecureField("请输入密码", text: $password)
                                    .focused($focusedField, equals: .password)
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(focusedField == .password ? Color.forest : Color.clear, lineWidth: 2)
                            )

                            if !password.isEmpty && !password.isValidPassword {
                                Text("密码至少需要6位")
                                    .font(.caption2)
                                    .foregroundStyle(Color.terracotta)
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Login button
                    Button {
                        Task { await authViewModel.login(email: email, password: password) }
                    } label: {
                        HStack {
                            if authViewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("登录")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(isValid ? Color.forest : Color.forest.opacity(0.5))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(!isValid || authViewModel.isLoading)
                    .padding(.horizontal)

                    // Divider
                    HStack {
                        Rectangle().fill(Color.secondary.opacity(0.3)).frame(height: 1)
                        Text("或")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Rectangle().fill(Color.secondary.opacity(0.3)).frame(height: 1)
                    }
                    .padding(.horizontal)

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
                    .padding(.horizontal)

                    Spacer()
                }
            }
        }
        .navigationTitle("登录")
        .navigationBarTitleDisplayMode(.inline)
    }
}
