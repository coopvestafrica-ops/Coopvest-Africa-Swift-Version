import Foundation

#if canImport(Security)
import Security
#endif

/// API Client for making network requests
public class ApiClient {
    private var baseURL: String
    private var session: URLSession
    private var accessToken: String?
    
    public static let shared = ApiClient()
    
    private init() {
        self.baseURL = AppConfig.apiBaseUrl
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = AppConfig.apiTimeout
        configuration.timeoutIntervalForResource = AppConfig.apiTimeout
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - Configuration
    
    public func setBaseURL(_ url: String) {
        self.baseURL = url
    }
    
    public func setAccessToken(_ token: String?) {
        self.accessToken = token
    }
    
    public func reset() {
        self.baseURL = AppConfig.apiBaseUrl
        self.accessToken = nil
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = AppConfig.apiTimeout
        configuration.timeoutIntervalForResource = AppConfig.apiTimeout
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - HTTP Methods
    
    public func get(
        _ path: String,
        queryParameters: [String: Any]? = nil
    ) async throws -> Any {
        return try await request(
            method: "GET",
            path: path,
            queryParameters: queryParameters,
            body: nil
        )
    }
    
    public func post(
        _ path: String,
        body: [String: Any]? = nil
    ) async throws -> Any {
        return try await request(
            method: "POST",
            path: path,
            queryParameters: nil,
            body: body
        )
    }
    
    public func put(
        _ path: String,
        body: [String: Any]? = nil
    ) async throws -> Any {
        return try await request(
            method: "PUT",
            path: path,
            queryParameters: nil,
            body: body
        )
    }
    
    public func patch(
        _ path: String,
        body: [String: Any]? = nil
    ) async throws -> Any {
        return try await request(
            method: "PATCH",
            path: path,
            queryParameters: nil,
            body: body
        )
    }
    
    public func delete(
        _ path: String,
        body: [String: Any]? = nil
    ) async throws -> Any {
        return try await request(
            method: "DELETE",
            path: path,
            queryParameters: nil,
            body: body
        )
    }
    
    private func request(
        method: String,
        path: String,
        queryParameters: [String: Any]?,
        body: [String: Any]?
    ) async throws -> Any {
        var urlString = baseURL + path
        
        if let queryParameters = queryParameters {
            var queryItems: [URLQueryItem] = []
            for (key, value) in queryParameters {
                queryItems.append(URLQueryItem(name: key, value: "\(value)"))
            }
            var components = URLComponents(string: urlString)
            components?.queryItems = queryItems
            urlString = components?.string ?? urlString
        }
        
        guard let url = URL(string: urlString) else {
            throw NetworkException(message: "Invalid URL")
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        if let token = accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkException(message: "Invalid response")
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            if data.isEmpty {
                return [:]
            }
            if let json = try? JSONSerialization.jsonObject(with: data) {
                return json
            }
            return data
        case 400:
            throw ValidationException(message: "Bad request")
        case 401:
            throw AuthException(message: "Unauthorized. Please login again.")
        case 403:
            throw AuthException(message: "Access forbidden")
        case 404:
            throw ServerException(message: "Resource not found", statusCode: 404)
        case 500:
            throw ServerException(message: "Server error. Please try again later.", statusCode: 500)
        default:
            let errorMessage = String(data: data, encoding: .utf8) ?? "An error occurred"
            throw ServerException(message: errorMessage, statusCode: httpResponse.statusCode)
        }
    }
}

// MARK: - Error Types

public class ApiException: Error, LocalizedError {
    public let message: String
    public let statusCode: Int?
    public let errorCode: String?
    
    public init(message: String, statusCode: Int? = nil, errorCode: String? = nil) {
        self.message = message
        self.statusCode = statusCode
        self.errorCode = errorCode
    }
    
    public var errorDescription: String? {
        return message
    }
}

public class NetworkException: ApiException {
    public override init(message: String) {
        super.init(message: message)
    }
}

public class ValidationException: ApiException {
    public override init(message: String) {
        super.init(message: message, statusCode: 400)
    }
}

public class AuthException: ApiException {
    public override init(message: String) {
        super.init(message: message, statusCode: 401)
    }
}

public class ServerException: ApiException {
    public override init(message: String, statusCode: Int? = nil) {
        super.init(message: message, statusCode: statusCode)
    }
}

// MARK: - Result Type

public struct ApiResult<T: Codable> {
    public let data: T?
    public let error: String?
    public let isSuccess: Bool
    
    public init(data: T?, error: String?, isSuccess: Bool) {
        self.data = data
        self.error = error
        self.isSuccess = isSuccess
    }
    
    public static func success(_ data: T) -> ApiResult<T> {
        return ApiResult(data: data, error: nil, isSuccess: true)
    }
    
    public static func error(_ error: String) -> ApiResult<T> {
        return ApiResult(data: nil, error: error, isSuccess: false)
    }
}

/// Token Storage using Keychain (iOS/macOS only)
public class TokenStorage {
    private static let accessTokenKey = "coopvest_access_token"
    private static let refreshTokenKey = "coopvest_refresh_token"
    private static let serviceName = "com.coopvestafrica.app"
    
    // Fallback storage for non-Apple platforms
    private static var fallbackTokens: (access: String?, refresh: String?) = (nil, nil)
    
    public static func saveTokens(accessToken: String, refreshToken: String?) throws {
#if canImport(Security)
        try save(accessToken, for: accessTokenKey)
        if let refreshToken = refreshToken {
            try save(refreshToken, for: refreshTokenKey)
        }
#else
        fallbackTokens = (accessToken, refreshToken)
#endif
    }
    
    public static func getAccessToken() -> String? {
#if canImport(Security)
        return get(accessTokenKey)
#else
        return fallbackTokens.access
#endif
    }
    
    public static func getRefreshToken() -> String? {
#if canImport(Security)
        return get(refreshTokenKey)
#else
        return fallbackTokens.refresh
#endif
    }
    
    public static func clearTokens() {
#if canImport(Security)
        delete(accessTokenKey)
        delete(refreshTokenKey)
#else
        fallbackTokens = (nil, nil)
#endif
    }
    
    public static func hasToken() -> Bool {
        return getAccessToken() != nil
    }
    
    // MARK: - Private Methods (Keychain)
    
#if canImport(Security)
    private static func save(_ value: String, for key: String) throws {
        guard let data = value.data(using: .utf8) else {
            throw NetworkException(message: "Failed to encode value")
        }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        
        guard status == errSecSuccess else {
            throw NetworkException(message: "Failed to save to keychain")
        }
    }
    
    private static func get(_ key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let string = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return string
    }
    
    private static func delete(_ key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key
        ]
        
        SecItemDelete(query as CFDictionary)
    }
#endif
}