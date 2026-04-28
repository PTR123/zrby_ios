import Foundation
import ImageIO
import UniformTypeIdentifiers

final class UploadService {
    private let session = URLSession.shared

    func compressImage(_ data: Data) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, [
                  kCGImageSourceThumbnailMaxPixelSize: AppConfig.maxImageDimension,
                  kCGImageSourceCreateThumbnailFromImageAlways: true,
              ] as CFDictionary) else { return nil }

        let mutableData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(mutableData, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }

        CGImageDestinationAddImage(destination, cgImage, [
            kCGImageDestinationLossyCompressionQuality: AppConfig.jpegCompressionQuality,
        ] as CFDictionary)

        guard CGImageDestinationFinalize(destination) else { return nil }
        return mutableData as Data
    }

    func uploadImage(data: Data) async throws -> String {
        guard let compressed = compressImage(data) else {
            throw APIError(message: "图片压缩失败", statusCode: nil)
        }

        let boundary = UUID().uuidString
        let url = URL(string: "\(AppConfig.apiBaseURL)/upload/image")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = AppConfig.uploadTimeout
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        if let token = KeychainService.shared.load() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var body = Data()
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"photo.jpg\"\r\n")
        body.append("Content-Type: image/jpeg\r\n\r\n")
        body.append(compressed)
        body.append("\r\n--\(boundary)--\r\n")
        request.httpBody = body

        let (responseData, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw APIError(message: "图片上传失败", statusCode: (response as? HTTPURLResponse)?.statusCode)
        }

        struct UploadResponse: Codable { let url: String }
        let result = try JSONDecoder().decode(UploadResponse.self, from: responseData)
        return result.url
    }
}

private extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) { append(data) }
    }
}
