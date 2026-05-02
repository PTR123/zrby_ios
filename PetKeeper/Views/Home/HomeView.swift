import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var petViewModel = PetListViewModel()
    @State private var showSpeciesList = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    greetingSection
                    petQuickAccess
                    categorySection
                }
                .padding()
            }
            .navigationTitle("自然不语")
            .task { await petViewModel.load() }
            .refreshable { await petViewModel.load() }
        }
    }

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("你好，\(authViewModel.currentUser?.username ?? "自然爱好者")")
                .font(.title2)
                .fontWeight(.bold)
            Text("今天想了解什么？")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var petQuickAccess: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("我的宠物")
                    .font(.headline)
                Spacer()
                NavigationLink {
                    PetListView()
                } label: {
                    Text("查看全部")
                        .font(.caption)
                }
            }

            if petViewModel.pets.isEmpty {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .frame(height: 80)
                    .overlay {
                        Text("还没有宠物，去添加一只吧")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(petViewModel.pets.prefix(5))) { pet in
                            NavigationLink(value: pet) {
                                VStack(spacing: 6) {
                                    AsyncImageView(urlString: pet.image)
                                        .frame(width: 60, height: 60)
                                        .clipShape(Circle())
                                    Text(pet.name)
                                        .font(.caption)
                                        .lineLimit(1)
                                }
                                .frame(width: 70)
                            }
                        }
                    }
                }
            }
        }
        .navigationDestination(for: Pet.self) { pet in
            PetDetailView(petId: pet.id)
        }
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("物种分类")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(AppConfig.categories, id: \.self) { cat in
                    NavigationLink {
                        SpeciesListView()
                    } label: {
                        categoryCard(cat)
                    }
                }
            }
        }
    }

    private func categoryCard(_ cat: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: iconForCategory(cat))
                .font(.title2)
                .foregroundStyle(Color.forest)
            Text(AppConfig.categoryNames[cat] ?? cat)
                .font(.caption)
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.forestLight)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func iconForCategory(_ cat: String) -> String {
        switch cat {
        case "insect": "ant"
        case "reptile": "tortoise"
        case "aquatic": "fish"
        case "bird": "bird"
        case "exotic": "pawprint"
        default: "leaf"
        }
    }
}
