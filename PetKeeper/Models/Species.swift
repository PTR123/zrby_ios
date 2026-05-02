import Foundation

struct Species: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let scientificName: String
    let category: String
    let subcategory: String?
    let image: String?
    let difficulty: String?
    let temperatureMin: Int?
    let temperatureMax: Int?
    let humidityMin: Int?
    let humidityMax: Int?
    let lifespan: String?
    let origin: String?
    let diet: [String]?
    let feedingFrequency: String?
    let enclosureSize: String?
    let substrate: [String]?
    let decor: [String]?
    let lifecycle: [String]?
    let diseases: [String]?

    var dietArray: [String] { diet ?? [] }
    var substrateArray: [String] { substrate ?? [] }
    var decorArray: [String] { decor ?? [] }
    var lifecycleArray: [String] { lifecycle ?? [] }
    var diseasesArray: [String] { diseases ?? [] }

    var categoryName: String {
        AppConfig.categoryNames[category] ?? category
    }

    var difficultyLabel: String {
        switch difficulty {
        case "beginner": "入门"
        case "intermediate": "进阶"
        case "advanced": "高级"
        default: difficulty ?? ""
        }
    }
}
