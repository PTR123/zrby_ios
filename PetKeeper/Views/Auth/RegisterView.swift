import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    @State private var email = ""
    @State private var username = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var validationError: String?

    private var isValid: Bool {
        email.isValidEmail
        && username.isValidUsername
        && password.isValidPassword
        && password == confirmPassword
    }

    var body: some View {
        Form {
            Section {
                TextField("邮箱", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()

                TextField("用户名（3-20字符）", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                SecureField("密码（至少6位）", text: $password)
                SecureField("确认密码", text: $confirmPassword)
            } header: {
                Text("注册")
            }

            if let error = validationError {
                Section {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }

            Section {
                Button {
                    register()
                } label: {
                    HStack {
                        Spacer()
                        if authViewModel.isLoading {
                            ProgressView()
                        } else {
                            Text("注册")
                                .fontWeight(.semibold)
                        }
                        Spacer()
                    }
                }
                .disabled(!isValid || authViewModel.isLoading)
            }
        }
        .navigationTitle("注册")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func register() {
        guard password == confirmPassword else {
            validationError = "两次密码不一致"
            return
        }
        validationError = nil
        Task {
            await authViewModel.register(email: email, username: username, password: password)
        }
    }
}
