import Foundation

/// App Configuration
/// Contains all app-level configuration constants
public struct AppConfig {
    // MARK: - App Info
    public static let appName = "Coopvest Africa"
    public static let appVersion = "1.0.0"
    public static let appBuild = "1"
    
    // MARK: - API Configuration
    public static let apiBaseUrl = "https://coopvest-api.onrender.com"
    public static let apiTimeout: TimeInterval = 60
    public static let maxRetries = 3
    
    // MARK: - Session Configuration
    public static let sessionTimeout: TimeInterval = 30 * 60 // 30 minutes
    public static let tokenRefreshThreshold: TimeInterval = 5 * 60 // 5 minutes
    
    // MARK: - Loan Configuration
    public static let loanMultiplier = 3.0
    public static let loanEligibilityMonths = 6
    public static let loanTenures = [3, 6, 12]
    public static let baseInterestRate = 10.0
    public static let guarantorsRequired = 3
    public static let maxGuarantorLimit = 5_000_000.0
    
    // MARK: - Monthly Deductions Configuration
    public static let agmLevy = 1000.0
    public static let developmentLevy = 500.0
    public static let totalMonthlyLevies = 1500.0
    public static let entranceFee = 5000.0
    
    // MARK: - Contribution Configuration
    public static let minContribution = 5000.0
    public static let maxContribution = 500_000.0
    
    // MARK: - QR Code Configuration
    public static let qrCodeExpiry: TimeInterval = 7 * 24 * 60 * 60 // 7 days
    
    // MARK: - Cache Configuration
    public static let cacheExpiry: TimeInterval = 24 * 60 * 60 // 24 hours
    public static let maxCacheSize = 100 // MB
    
    // MARK: - Feature Flags
    public static let enableBiometric = true
    public static let enableOfflineMode = true
    public static let enableAnalytics = true
    public static let enableCrashlytics = true
    
    // MARK: - Pagination
    public static let pageSize = 20
    public static let maxPages = 100
    
    // MARK: - Validation
    public static let minPasswordLength = 8
    public static let maxPasswordLength = 128
    public static let pinLength = 4
    public static let maxPinAttempts = 3
    
    // MARK: - Localization
    public static let defaultLanguage = "en"
    public static let defaultCurrency = "NGN"
    public static let defaultCountry = "NG"
    
    // MARK: - Date & Time
    public static let dateFormat = "dd/MM/yyyy"
    public static let timeFormat = "HH:mm"
    public static let dateTimeFormat = "dd/MM/yyyy HH:mm"
    
    // MARK: - Notification Configuration
    public static let notificationTimeout: TimeInterval = 5
    public static let maxNotifications = 50
    
    // MARK: - Supabase Configuration
    public static let supabaseUrl = "https://nyoauzqezpxeonmrxxgi.supabase.co"
    public static let supabaseAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im55b2F1enFlenB4ZW9ubXJ4eGdpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQyODI3MzUsImV4cCI6MjA4OTg1ODczNX0.5WfECoO2Xu5VfBzFbQd2CA8rIeBVnOkiKmnnbYRA8VU"
}

/// Environment Configuration
public enum Environment: String, CaseIterable {
    case dev
    case staging
    case production
    
    var apiBaseUrl: String {
        switch self {
        case .dev:
            return "https://coopvest-api-dev.onrender.com"
        case .staging:
            return "https://coopvest-api-staging.onrender.com"
        case .production:
            return "https://coopvest-api.onrender.com"
        }
    }
    
    var debugMode: Bool {
        switch self {
        case .dev:
            return true
        case .staging:
            return true
        case .production:
            return false
        }
    }
}

/// Environment Context
public class EnvironmentContext {
    public static var current: Environment = .dev
    
    public static func setEnvironment(_ env: Environment) {
        current = env
    }
}