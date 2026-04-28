import Foundation

final class PetService {
    private let network = NetworkService.shared

    func list() async throws -> [Pet] {
        try await network.request("pets")
    }

    func detail(id: String) async throws -> Pet {
        try await network.request("pets/\(id)")
    }

    func create(name: String, species: String, birthDate: String, acquisitionDate: String, image: String? = nil) async throws -> Pet {
        var body: [String: Any] = [
            "name": name,
            "species": species,
            "birthDate": birthDate,
            "acquisitionDate": acquisitionDate,
        ]
        if let image { body["image"] = image }
        return try await network.request("pets", method: .post, body: body)
    }

    func update(id: String, name: String? = nil, species: String? = nil, birthDate: String? = nil, acquisitionDate: String? = nil, image: String? = nil) async throws -> Pet {
        var body: [String: Any] = [:]
        if let name { body["name"] = name }
        if let species { body["species"] = species }
        if let birthDate { body["birthDate"] = birthDate }
        if let acquisitionDate { body["acquisitionDate"] = acquisitionDate }
        if let image { body["image"] = image }
        return try await network.request("pets/\(id)", method: .put, body: body)
    }

    func delete(id: String) async throws -> MessageResponse {
        try await network.request("pets/\(id)", method: .delete)
    }

    func records(petId: String) async throws -> [Record] {
        try await network.request("pets/\(petId)/records")
    }

    func addRecord(petId: String, type: String, date: String, notes: String? = nil, image: String? = nil, weight: Double? = nil, length: Double? = nil) async throws -> Record {
        var body: [String: Any] = ["type": type, "date": date]
        if let notes { body["notes"] = notes }
        if let image { body["image"] = image }
        if let weight { body["weight"] = weight }
        if let length { body["length"] = length }
        return try await network.request("pets/\(petId)/records", method: .post, body: body)
    }
}

struct MessageResponse: Codable {
    let message: String
}
