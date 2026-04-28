import Foundation

final class SpeciesService {
    private let network = NetworkService.shared

    func list(category: String? = nil, subcategory: String? = nil, search: String? = nil) async throws -> [Species] {
        var path = "species?"
        if let category, !category.isEmpty { path += "category=\(category)&" }
        if let subcategory, !subcategory.isEmpty { path += "subcategory=\(subcategory)&" }
        if let search, !search.isEmpty { path += "search=\(search.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&" }
        return try await network.request(path)
    }

    func detail(id: String) async throws -> Species {
        try await network.request("species/\(id)")
    }
}
