import SwiftUI

struct RootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        Group {
            if authViewModel.isLoading && authViewModel.currentUser == nil {
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.2)
                    Text("自然不语")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.forest)
                }
            } else if authViewModel.isAuthenticated {
                MainTabView()
            } else {
                WelcomeView()
            }
        }
        .task {
            await authViewModel.restoreSession()
        }
        .alert("提示", isPresented: .constant(authViewModel.errorMessage != nil)) {
            Button("确定") { authViewModel.errorMessage = nil }
        } message: {
            Text(authViewModel.errorMessage ?? "")
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("首页", systemImage: "house") {
                HomeView()
            }
            Tab("图鉴", systemImage: "book") {
                SpeciesListView()
            }
            Tab("我的宠物", systemImage: "pawprint") {
                PetListView()
            }
            Tab("我的", systemImage: "person") {
                ProfileView()
            }
        }
        .tint(Color.forest)
    }
}
