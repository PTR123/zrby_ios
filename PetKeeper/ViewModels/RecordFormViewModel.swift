import Foundation
import PhotosUI

@MainActor
final class RecordFormViewModel: ObservableObject {
    @Published var type = "feeding"
    @Published var date = Date()
    @Published var notes = ""
    @Published var weight: String = ""
    @Published var length: String = ""
    @Published var selectedPhoto: PhotosPickerItem?
    @Published var imageData: Data?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let petId: String
    private let petService = PetService()
    private let uploadService = UploadService()

    init(petId: String) {
        self.petId = petId
    }

    func handlePhotoSelection() async {
        guard let item = selectedPhoto,
              let data = try? await item.loadTransferable(type: Data.self) else { return }
        imageData = data
    }

    func save() async -> Bool {
        guard !notes.isEmpty else {
            errorMessage = "请填写备注"
            return false
        }

        isLoading = true
        errorMessage = nil

        do {
            var imageUrl: String?
            if let data = imageData {
                imageUrl = try await uploadService.uploadImage(data: data)
            }

            let dateStr = ISO8601DateFormatter().string(from: date)

            _ = try await petService.addRecord(
                petId: petId,
                type: type,
                date: dateStr,
                notes: notes.isEmpty ? nil : notes,
                image: imageUrl,
                weight: Double(weight),
                length: Double(length)
            )
            isLoading = false
            return true
        } catch {
            errorMessage = (error as? APIError)?.message ?? "保存失败"
            isLoading = false
            return false
        }
    }
}
