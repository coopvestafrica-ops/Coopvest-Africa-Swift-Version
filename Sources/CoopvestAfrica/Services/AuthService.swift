import Foundation

/// Authentication Service
public class AuthService {
    private let apiClient: ApiClient
    
    public static let shared = AuthService()
    
    private init() {
        self.apiClient = ApiClient.shared
    }
    
    // MARK: - Public Methods
    
    /// Login with email and password
    public func login(email: String, password: String, deviceId: String? = nil) async throws -> AuthResponse {
        let body: [String: Any] = [
            "email": email,
            "password": password,
            "device_id": deviceId ?? UUID().uuidString
        ]
        
        do {
            let response = try await apiClient.post("/auth/login", body: body)
            
            if let dict = response as? [String: Any] {
                let accessToken = dict["token"] as? String ?? dict["access_token"] as? String ?? ""
                let refreshToken = dict["refresh_token"] as? String ?? ""
                
                var user = User(
                    id: "",
                    email: email,
                    name: ""
                )
                
                if let userData = dict["user"] as? [String: Any] {
                    user = parseUser(from: userData)
                }
                
                let authResponse = AuthResponse(
                    accessToken: accessToken,
                    refreshToken: refreshToken,
                    user: user,
                    expiresAt: Date().addingTimeInterval(7 * 24 * 60 * 60)
                )
                
                // Save tokens
                try TokenStorage.saveTokens(
                    accessToken: accessToken,
                    refreshToken: refreshToken
                )
                
                // Set token for future requests
                apiClient.setAccessToken(accessToken)
                
                return authResponse
            }
            
            throw AuthException(message: "Invalid response format")
        } catch {
            throw error
        }
    }
    
    /// Register new user
    public func register(email: String, password: String, name: String, phone: String? = nil) async throws -> AuthResponse {
        var body: [String: Any] = [
            "email": email,
            "password": password,
            "name": name,
            "device_id": UUID().uuidString
        ]
        
        if let phone = phone {
            body["phone"] = phone
        }
        
        do {
            let response = try await apiClient.post("/auth/register", body: body)
            
            if let dict = response as? [String: Any] {
                let accessToken = dict["token"] as? String ?? dict["access_token"] as? String ?? ""
                let refreshToken = dict["refresh_token"] as? String ?? ""
                
                var user = User(
                    id: "",
                    email: email,
                    name: name,
                    phone: phone
                )
                
                if let userData = dict["user"] as? [String: Any] {
                    user = parseUser(from: userData)
                }
                
                let authResponse = AuthResponse(
                    accessToken: accessToken,
                    refreshToken: refreshToken,
                    user: user,
                    expiresAt: Date().addingTimeInterval(7 * 24 * 60 * 60)
                )
                
                try TokenStorage.saveTokens(
                    accessToken: accessToken,
                    refreshToken: refreshToken
                )
                
                apiClient.setAccessToken(accessToken)
                
                return authResponse
            }
            
            throw AuthException(message: "Invalid response format")
        } catch {
            throw error
        }
    }
    
    /// Logout user
    public func logout() async throws {
        do {
            _ = try await apiClient.post("/auth/logout", body: nil)
        } catch {
            // Ignore logout errors
        }
        
        TokenStorage.clearTokens()
        apiClient.setAccessToken(nil)
    }
    
    /// Refresh access token
    public func refreshToken(_ refreshToken: String) async throws -> AuthResponse {
        let body: [String: Any] = ["refresh_token": refreshToken]
        
        let response = try await apiClient.post("/auth/refresh", body: body)
        
        if let dict = response as? [String: Any] {
            let accessToken = dict["token"] as? String ?? dict["access_token"] as? String ?? ""
            let newRefreshToken = dict["refresh_token"] as? String ?? refreshToken
            
            var user = User(id: "", email: "", name: "")
            if let userData = dict["user"] as? [String: Any] {
                user = parseUser(from: userData)
            }
            
            let authResponse = AuthResponse(
                accessToken: accessToken,
                refreshToken: newRefreshToken,
                user: user,
                expiresAt: Date().addingTimeInterval(7 * 24 * 60 * 60)
            )
            
            try TokenStorage.saveTokens(
                accessToken: accessToken,
                refreshToken: newRefreshToken
            )
            
            apiClient.setAccessToken(accessToken)
            
            return authResponse
        }
        
        throw AuthException(message: "Failed to refresh token")
    }
    
    /// Get current user
    public func getCurrentUser() async throws -> User {
        let response = try await apiClient.get("/auth/me")
        
        if let dict = response as? [String: Any] {
            return parseUser(from: dict)
        }
        
        throw ServerException(message: "Failed to get user data")
    }
    
    /// Restore session from stored tokens
    public func restoreSession() async -> Bool {
        guard let token = TokenStorage.getAccessToken() else {
            return false
        }
        
        apiClient.setAccessToken(token)
        
        do {
            _ = try await getCurrentUser()
            return true
        } catch {
            // Try to refresh token
            if let refreshToken = TokenStorage.getRefreshToken() {
                do {
                    _ = try await refreshToken(refreshToken)
                    return true
                } catch {
                    TokenStorage.clearTokens()
                    return false
                }
            }
            return false
        }
    }
    
    /// Request password reset
    public func requestPasswordReset(email: String) async throws {
        let body: [String: Any] = ["email": email]
        _ = try await apiClient.post("/auth/forgot-password", body: body)
    }
    
    /// Reset password with OTP
    public func resetPassword(email: String, otp: String, newPassword: String) async throws {
        let body: [String: Any] = [
            "email": email,
            "otp": otp,
            "new_password": newPassword
        ]
        _ = try await apiClient.post("/auth/reset-password", body: body)
    }
    
    // MARK: - Private Methods
    
    private func parseUser(from dict: [String: Any]) -> User {
        return User(
            id: dict["id"] as? String ?? dict["userId"] as? String ?? "",
            email: dict["email"] as? String ?? "",
            phone: dict["phone"] as? String,
            name: dict["name"] as? String ?? "",
            dateOfBirth: dict["date_of_birth"] as? String,
            gender: dict["gender"] as? String,
            occupation: dict["occupation"] as? String,
            kycStatus: (dict["kycVerified"] as? Bool) == true ? "approved" : (dict["kyc_status"] as? String ?? "pending"),
            membershipStatus: dict["membershipStatus"] as? String ?? dict["membership_status"] as? String ?? "active",
            idType: dict["id_type"] as? String,
            idNumber: dict["id_number"] as? String,
            address: dict["address"] as? String,
            city: dict["city"] as? String,
            state: dict["state"] as? String,
            country: dict["country"] as? String,
            profilePicture: dict["profile_picture"] as? String ?? dict["profilePicture"] as? String,
            referralCode: dict["referral_code"] as? String ?? dict["referralCode"] as? String,
            isEmailVerified: dict["isEmailVerified"] as? Bool ?? dict["is_email_verified"] as? Bool ?? false,
            createdAt: parseDate(dict["createdAt"] ?? dict["created_at"]),
            updatedAt: parseOptionalDate(dict["updatedAt"] ?? dict["updated_at"])
        )
    }
    
    private func parseDate(_ value: Any?) -> Date {
        if let string = value as? String {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = formatter.date(from: string) {
                return date
            }
            
            let simpleFormatter = DateFormatter()
            simpleFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
            if let date = simpleFormatter.date(from: string) {
                return date
            }
        }
        return Date()
    }
    
    private func parseOptionalDate(_ value: Any?) -> Date? {
        if let string = value as? String {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = formatter.date(from: string) {
                return date
            }
        }
        return nil
    }
}