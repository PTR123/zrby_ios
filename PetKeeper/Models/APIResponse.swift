import Foundation

struct APIError: LocalizedError {
    let message: String
    let statusCode: Int?

    var errorDescription: String? { message }

    static let unauthorized = APIError(message: "登录已过期，请重新登录", statusCode: 401)
    static let networkError = APIError(message: "网络连接失败，请检查网络设置", statusCode: nil)
    static let decodingError = APIError(message: "数据解析失败", statusCode: nil)
    static let unknown = APIError(message: "未知错误", statusCode: nil)
}
