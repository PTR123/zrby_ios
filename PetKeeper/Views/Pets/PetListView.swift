import SwiftUI

struct PetListView: View {
    @StateObject private var viewModel = PetListViewModel()
    @State private var showAddPet = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.pets.isEmpty {
                    ProgressView("加载中...")
                } else if viewModel.pets.isEmpty {
                    emptyState
                } else {
                    petList
                }
            }
            .navigationTitle("我的宠物")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddPet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .task { await viewModel.load() }
            .refreshable { await viewModel.load() }
            .sheet(isPresented: $showAddPet) {
                NavigationStack {
                    PetFormView()
                }
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "还没有宠物",
            systemImage: "pawprint",
            description: Text("点击右上角 + 添加你的第一只宠物")
        )
    }

    private var petList: some View {
        List {
            ForEach(viewModel.pets) { pet in
                NavigationLink(value: pet) {
                    petRow(pet)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        Task { await viewModel.deletePet(id: pet.id) }
                    } label: {
                        Label("删除", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationDestination(for: Pet.self) { pet in
            PetDetailView(petId: pet.id)
        }
    }

    private func petRow(_ pet: Pet) -> some View {
        HStack(spacing: 12) {
            AsyncImageView(urlString: pet.image)
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 4) {
                Text(pet.name)
                    .font(.headline)

                Text(pet.species)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let birthDate = pet.birthDate.parsedDate {
                    Text(birthDate.ageString())
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
