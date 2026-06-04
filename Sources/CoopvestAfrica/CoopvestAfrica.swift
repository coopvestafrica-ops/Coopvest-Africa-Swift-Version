import Foundation

/// CoopvestAfrica
/// A Swift library for Coopvest Africa cooperative financial services
/// 
/// This library provides models, services, and view models for building
/// iOS/macOS applications for Coopvest Africa's mobile banking platform.
///
/// ## Features
/// - Secure authentication with Supabase
/// - Wallet and savings management
/// - Loan applications and guarantor workflows
/// - KYC submission and verification
/// - Transaction history and statements
///
/// ## Usage
///
/// ```swift
/// import CoopvestAfrica
///
/// // Initialize the API client
/// ApiClient.shared.setBaseURL("https://your-api.com")
///
/// // Login
/// let authService = AuthService.shared
/// let response = try await authService.login(email: "user@example.com", password: "password")
/// print("Logged in as \(response.user.name)")
/// ```
public struct CoopvestAfrica {
    public static let version = "1.0.0"
    public static let name = "CoopvestAfrica"
    
    /// Initialize the library
    public static func initialize() {
        // Setup any global configuration here
        EnvironmentContext.setEnvironment(.production)
    }
    
    /// Configure the library for a specific environment
    public static func configure(environment: Environment) {
        EnvironmentContext.setEnvironment(environment)
        ApiClient.shared.setBaseURL(environment.apiBaseUrl)
    }
}

// MARK: - Re-export modules

@_exported import struct Foundation.Date
@_exported import struct Foundation.UUID
@_exported import struct Foundation.URL