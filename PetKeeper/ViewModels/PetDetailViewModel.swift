import Foundation

@MainActor
final class PetDetailViewModel: ObservableObject {
    @Published var pet: Pet?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = PetService()

    var records: [Record] { pet?.records ?? [] }

    var groupedRecords: [(String, [Record])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return Dictionary(grouping: records) { record in
            formatter.string(from: record.date.parsedDate ?? Date())
        }.sorted { $0.key > $1.key }
    }

    func load(id: String) async {
        isLoading = true
        errorMessage = nil
        do {
            pet = try await service.detail(id: id)
        } catch {
            errorMessage = (error as? APIError)?.message ?? "加载失败"
        }
        isLoading = false
    }

    func deletePet() async {
        guard let petId = pet?.id else { return }
        do {
            try await service.delete(id: petId)
        } catch {
            errorMessage = (error as? APIError)?.message ?? "删除失败"
        }
    }
}
