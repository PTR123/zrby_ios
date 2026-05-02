import SwiftUI

struct SpeciesListView: View {
    @StateObject private var viewModel = SpeciesListViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                categoryPicker
                searchField

                if viewModel.isLoading && viewModel.species.isEmpty {
                    Spacer()
                    ProgressView("加载中...")
                    Spacer()
                } else if let error = viewModel.errorMessage {
                    Spacer()
                    errorView(error)
                    Spacer()
                } else {
                    speciesGrid
                }
            }
            .navigationTitle("物种图鉴")
            .task { await viewModel.load() }
            .refreshable { await viewModel.load() }
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                categoryChip("全部", tag: nil)
                ForEach(AppConfig.categories, id: \.self) { cat in
                    categoryChip(AppConfig.categoryNames[cat] ?? cat, tag: cat)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    private func categoryChip(_ label: String, tag: String?) -> some View {
        Button {
            viewModel.selectCategory(tag)
        } label: {
            Text(label)
                .font(.subheadline)
                .fontWeight(viewModel.selectedCategory == tag ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(viewModel.selectedCategory == tag ? Color.forest : Color.forestLight)
                .foregroundStyle(viewModel.selectedCategory == tag ? .white : Color.forest)
                .clipShape(Capsule())
        }
    }

    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("搜索物种", text: $viewModel.searchText)
        }
        .padding(10)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .padding(.horizontal)
        .padding(.bottom, 8)
    }

    private var speciesGrid: some View {
        let items = viewModel.filteredSpecies
        return ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(items) { item in
                    NavigationLink(value: item) {
                        speciesCard(item)
                    }
                }
            }
            .padding()
        }
        .navigationDestination(for: Species.self) { species in
            SpeciesDetailView(speciesId: species.id)
        }
    }

    private func speciesCard(_ item: Species) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImageView(urlString: item.image)
                .frame(height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(item.name)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(1)

            Text(item.scientificName)
                .font(.caption)
                .foregroundStyle(.secondary)
                .italic()
                .lineLimit(1)

            HStack {
                Text(item.categoryName)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.forestLight)
                    .foregroundStyle(Color.forest)
                    .clipShape(Capsule())

                if let difficulty = item.difficulty {
                    Text(item.difficultyLabel)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(difficulty == "beginner" ? Color.green.opacity(0.15) : difficulty == "advanced" ? Color.red.opacity(0.15) : Color.orange.opacity(0.15))
                        .foregroundStyle(difficulty == "beginner" ? .green : difficulty == "advanced" ? .red : .orange)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(8)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(Color.terracotta)
            Text(message)
                .foregroundStyle(.secondary)
            Button("重试") { Task { await viewModel.load() } }
                .buttonStyle(.bordered)
        }
    }
}
