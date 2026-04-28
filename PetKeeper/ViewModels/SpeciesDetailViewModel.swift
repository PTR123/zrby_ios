import Foundation

@MainActor
final class SpeciesDetailViewModel: ObservableObject {
    @Published var species: Species?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = SpeciesService()

    func load(id: String) async {
        isLoading = true
        errorMessage = nil
        do {
            species = try await service.detail(id: id)
        } catch {
            errorMessage = (error as? APIError)?.message ?? "加载失败"
        }
        isLoading = false
    }
}
