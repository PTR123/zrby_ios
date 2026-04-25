import Foundation

enum AppConfig {
    #if DEBUG
    static let apiBaseURL = "http://localhost:3001/api"
    #else
    static let apiBaseURL = "https://pet-keeper-backend-production.up.railway.app/api"
    #endif

    static let requestTimeout: TimeInterval = 30
    static let uploadTimeout: TimeInterval = 60
    static let maxImageDimension: CGFloat = 2048
    static let jpegCompressionQuality: CGFloat = 0.75

    static let recordTypes = ["molt", "feeding", "weighing", "water_change", "treatment", "breeding", "other"]

    static let categories = ["insect", "reptile", "aquatic", "bird", "exotic"]
    static let categoryNames: [String: String] = [
        "insect": "昆虫",
        "reptile": "爬宠",
        "aquatic": "水族",
        "bird": "鸟类",
        "exotic": "异宠",
    ]
}
