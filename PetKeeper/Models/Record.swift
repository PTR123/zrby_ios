import Foundation

struct Record: Codable, Identifiable, Hashable {
    let id: String
    let petId: String
    let type: String
    let date: String
    let notes: String?
    let image: String?
    let weight: Double?
    let length: Double?
    let createdAt: String?
    let updatedAt: String?

    var typeLabel: String {
        switch type {
        case "molt": "蜕皮"
        case "feeding": "喂食"
        case "weighing": "称重"
        case "water_change": "换水"
        case "treatment": "治疗"
        case "breeding": "繁殖"
        case "other": "其他"
        default: type
        }
    }

    var typeIcon: String {
        switch type {
        case "molt": "arrow.triangle.2.circlepath"
        case "feeding": "fork.knife"
        case "weighing": "scalemass"
        case "water_change": "drop"
        case "treatment": "cross.case"
        case "breeding": "heart"
        case "other": "note.text"
        default: "circle"
        }
    }
}
