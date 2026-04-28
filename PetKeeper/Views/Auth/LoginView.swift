import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""

    private var isValid: Bool {
        !email.isEmpty && !password.isEmpty
    }

    var body: some View {
        Form {
            Section {
                TextField("邮箱", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()

                SecureField("密码", text: $password)
            } header: {
                Text("登录")
            }

            Section {
                Button {
                    Task { await authViewModel.login(email: email, password: password) }
                } label: {
                    HStack {
                        Spacer()
                        if authViewModel.isLoading {
                            ProgressView()
                        } else {
                            Text("登录")
                                .fontWeight(.semibold)
                        }
                        Spacer()
                    }
                }
                .disabled(!isValid || authViewModel.isLoading)
            }

            Section {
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
                .frame(height: 45)
            }
        }
        .navigationTitle("登录")
        .navigationBarTitleDisplayMode(.inline)
    }
}
