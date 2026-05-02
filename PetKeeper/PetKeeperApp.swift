import SwiftUI

@main
struct PetKeeperApp: App {
    @StateObject private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authViewModel)
                .tint(Color.forest)
        }
    }
}
