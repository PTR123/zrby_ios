import Foundation

@MainActor
final class PetListViewModel: ObservableObject {
    @Published var pets: [Pet] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = PetService()

    func load() async {
        isLoading = true
        errorMessage = nil
        do {
            pets = try await service.list()
        } catch {
            errorMessage = (error as? APIError)?.message ?? "加载失败"
        }
        isLoading = false
    }

    func deletePet(id: String) async {
        do {
            try await service.delete(id: id)
            pets.removeAll { $0.id == id }
        } catch {
            errorMessage = (error as? APIError)?.message ?? "删除失败"
        }
    }
}
