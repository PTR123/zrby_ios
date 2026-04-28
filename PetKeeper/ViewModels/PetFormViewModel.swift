import Foundation
import PhotosUI

@MainActor
final class PetFormViewModel: ObservableObject {
    @Published var name = ""
    @Published var species = ""
    @Published var birthDate = Date()
    @Published var acquisitionDate = Date()
    @Published var imageData: Data?
    @Published var selectedPhoto: PhotosPickerItem?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var uploadedImageUrl: String?

    var isEditing: Bool { petId != nil }
    private let petId: String?
    private let petService = PetService()
    private let uploadService = UploadService()

    init(pet: Pet? = nil) {
        self.petId = pet?.id
        if let pet {
            name = pet.name
            species = pet.species
            if let bd = pet.birthDate.parsedDate { birthDate = bd }
            if let ad = pet.acquisitionDate.parsedDate { acquisitionDate = ad }
            uploadedImageUrl = pet.image
        }
    }

    func handlePhotoSelection() async {
        guard let item = selectedPhoto,
              let data = try? await item.loadTransferable(type: Data.self) else { return }
        imageData = data
    }

    func save() async -> Bool {
        guard !name.isEmpty, !species.isEmpty else {
            errorMessage = "请填写名称和物种"
            return false
        }

        isLoading = true
        errorMessage = nil

        do {
            if let data = imageData {
                uploadedImageUrl = try await uploadService.uploadImage(data: data)
            }

            let birthStr = ISO8601DateFormatter().string(from: birthDate)
            let acquisitionStr = ISO8601DateFormatter().string(from: acquisitionDate)

            if let petId {
                _ = try await petService.update(
                    id: petId,
                    name: name,
                    species: species,
                    birthDate: birthStr,
                    acquisitionDate: acquisitionStr,
                    image: uploadedImageUrl
                )
            } else {
                _ = try await petService.create(
                    name: name,
                    species: species,
                    birthDate: birthStr,
                    acquisitionDate: acquisitionStr,
                    image: uploadedImageUrl
                )
            }
            isLoading = false
            return true
        } catch {
            errorMessage = (error as? APIError)?.message ?? "保存失败"
            isLoading = false
            return false
        }
    }
}
