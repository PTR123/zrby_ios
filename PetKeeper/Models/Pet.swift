import Foundation

struct Pet: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let species: String
    let image: String?
    let birthDate: String
    let acquisitionDate: String
    let userId: String
    let records: [Record]?
    let createdAt: String?
    let updatedAt: String?
}
