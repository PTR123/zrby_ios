import Foundation

@MainActor
final class SpeciesListViewModel: ObservableObject {
    @Published var species: [Species] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedCategory: String?
    @Published var searchText = ""

    private let service = SpeciesService()

    var filteredSpecies: [Species] {
        if searchText.isEmpty { return species }
        return species.filter {
            $0.name.contains(searchText) || $0.scientificName.localizedCaseInsensitiveContains(searchText)
        }
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        do {
            species = try await service.list(category: selectedCategory)
        } catch {
            errorMessage = (error as? APIError)?.message ?? "加载失败"
        }
        isLoading = false
    }

    func selectCategory(_ category: String?) {
        selectedCategory = category
        Task { await load() }
    }
}
