import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    @State private var email = ""
    @State private var username = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @FocusState private var focusedField: Field?

    enum Field { case email, username, password, confirmPassword }

    private var isValid: Bool {
        email.isValidEmail
        && username.isValidUsername
        && password.isValidPassword
        && password == confirmPassword
    }

    var body: some View {
        ZStack {
            Color.forestLight.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 40))
                            .foregroundStyle(Color.forest)

                        Text("创建账号")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(Color.forest)

                        Text("加入自然不语大家庭")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)

                    // Form
                    VStack(spacing: 16) {
                        // Email field
                        fieldGroup(
                            title: "邮箱",
                            icon: "envelope",
                            field: .email,
                            placeholder: "请输入邮箱",
                            text: $email,
                            isValid: email.isEmpty || email.isValidEmail,
                            error: "请输入有效的邮箱地址"
                        )

                        // Username field
                        fieldGroup(
                            title: "用户名",
                            icon: "person",
                            field: .username,
                            placeholder: "3-20个字符",
                            text: $username,
                            isValid: username.isEmpty || username.isValidUsername,
                            error: "用户名需3-20个字符，仅支持字母、数字、下划线和中文"
                        )

                        // Password field
                        VStack(alignment: .leading, spacing: 6) {
                            Text("密码")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            HStack(spacing: 12) {
                                Image(systemName: "lock")
                                    .foregroundStyle(focusedField == .password ? Color.forest : .secondary)

                                SecureField("至少6位", text: $password)
                                    .focused($focusedField, equals: .password)
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(focusedField == .password ? Color.forest : Color.clear, lineWidth: 2)
                            )

                            // Password strength indicator
                            if !password.isEmpty {
                                HStack(spacing: 4) {
                                    ForEach(0..<3, id: \.self) { index in
                                        Rectangle()
                                            .fill(passwordStrength >= index ? strengthColor(index) : Color.secondary.opacity(0.2))
                                            .frame(height: 4)
                                            .clipShape(RoundedRectangle(cornerRadius: 2))
                                    }
                                    Text(strengthText)
                                        .font(.caption2)
                                        .foregroundStyle(strengthColor(passwordStrength - 1))
                                }
                            }
                        }

                        // Confirm password field
                        VStack(alignment: .leading, spacing: 6) {
                            Text("确认密码")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            HStack(spacing: 12) {
                                Image(systemName: "lock.rotation")
                                    .foregroundStyle(focusedField == .confirmPassword ? Color.forest : .secondary)

                                SecureField("再次输入密码", text: $confirmPassword)
                                    .focused($focusedField, equals: .confirmPassword)

                                if !confirmPassword.isEmpty {
                                    Image(systemName: password == confirmPassword ? "checkmark.circle.fill" : "xmark.circle")
                                        .foregroundStyle(password == confirmPassword ? Color.forest : Color.terracotta)
                                }
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(focusedField == .confirmPassword ? Color.forest : Color.clear, lineWidth: 2)
                            )

                            if !confirmPassword.isEmpty && password != confirmPassword {
                                Text("两次密码不一致")
                                    .font(.caption2)
                                    .foregroundStyle(Color.terracotta)
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Register button
                    Button {
                        register()
                    } label: {
                        HStack {
                            if authViewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("注册")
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

                    // Error message
                    if let error = authViewModel.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle")
                            Text(error)
                        }
                        .font(.caption)
                        .foregroundStyle(Color.terracotta)
                        .padding()
                        .background(Color.terracotta.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .padding(.horizontal)
                    }

                    Spacer()
                }
            }
        }
        .navigationTitle("注册")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func fieldGroup(
        title: String,
        icon: String,
        field: Field,
        placeholder: String,
        text: Binding<String>,
        isValid: Bool,
        error: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(focusedField == field ? Color.forest : .secondary)

                TextField(placeholder, text: text)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focusedField, equals: field)
            }
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(focusedField == field ? Color.forest : Color.clear, lineWidth: 2)
            )

            if !text.wrappedValue.isEmpty && !isValid {
                Text(error)
                    .font(.caption2)
                    .foregroundStyle(Color.terracotta)
            }
        }
    }

    private var passwordStrength: Int {
        if password.isEmpty { return 0 }
        if password.count < 6 { return 1 }
        if password.count < 8 { return 2 }
        return 3
    }

    private func strengthColor(_ index: Int) -> Color {
        switch index {
        case 0: Color.terracotta
        case 1: Color.amber
        case 2: Color.forest
        default: Color.secondary
        }
    }

    private var strengthText: String {
        switch passwordStrength {
        case 1: "弱"
        case 2: "中等"
        case 3: "强"
        default: ""
        }
    }

    private func register() {
        guard password == confirmPassword else {
            authViewModel.errorMessage = "两次密码不一致"
            return
        }
        Task {
            await authViewModel.register(email: email, username: username, password: password)
        }
    }
}
