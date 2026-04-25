import Foundation

struct Species: Codable, Identifiable {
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
    let diet: String?
    let feedingFrequency: String?
    let enclosureSize: String?
    let substrate: String?
    let decor: String?
    let lifecycle: String?
    let diseases: String?

    var dietArray: [String] {
        guard let diet, let data = diet.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }

    var substrateArray: [String] {
        guard let substrate, let data = substrate.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }

    var decorArray: [String] {
        guard let decor, let data = decor.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }

    var lifecycleArray: [String] {
        guard let lifecycle, let data = lifecycle.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }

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
