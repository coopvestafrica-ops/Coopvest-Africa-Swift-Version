import Foundation

/// User Model
public struct User: Codable, Equatable {
    public let id: String
    public let email: String
    public let phone: String?
    public let name: String
    public let dateOfBirth: String?
    public let gender: String?
    public let occupation: String?
    public let kycStatus: String
    public let membershipStatus: String
    public let idType: String?
    public let idNumber: String?
    public let address: String?
    public let city: String?
    public let state: String?
    public let country: String?
    public let profilePicture: String?
    public let referralCode: String?
    public let isEmailVerified: Bool
    public let createdAt: Date
    public let updatedAt: Date?
    
    public init(
        id: String,
        email: String,
        phone: String? = nil,
        name: String,
        dateOfBirth: String? = nil,
        gender: String? = nil,
        occupation: String? = nil,
        kycStatus: String = "pending",
        membershipStatus: String = "active",
        idType: String? = nil,
        idNumber: String? = nil,
        address: String? = nil,
        city: String? = nil,
        state: String? = nil,
        country: String? = nil,
        profilePicture: String? = nil,
        referralCode: String? = nil,
        isEmailVerified: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.email = email
        self.phone = phone
        self.name = name
        self.dateOfBirth = dateOfBirth
        self.gender = gender
        self.occupation = occupation
        self.kycStatus = kycStatus
        self.membershipStatus = membershipStatus
        self.idType = idType
        self.idNumber = idNumber
        self.address = address
        self.city = city
        self.state = state
        self.country = country
        self.profilePicture = profilePicture
        self.referralCode = referralCode
        self.isEmailVerified = isEmailVerified
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    public var canRequestTermination: Bool {
        return membershipStatus == "active" ||
               membershipStatus == "suspended" ||
               membershipStatus == "inactive"
    }
    
    public var isTerminated: Bool {
        return membershipStatus == "terminated"
    }
    
    public var isTerminationPending: Bool {
        return membershipStatus == "pending_termination"
    }
    
    public var membershipDurationMonths: Int {
        let now = Date()
        return Int(now.timeIntervalSince(createdAt) / (30 * 24 * 60 * 60))
    }
    
    public func isEligibleForLoan(requiredMonths: Int) -> Bool {
        return membershipDurationMonths >= requiredMonths
    }
}

/// Auth Response Model
public struct AuthResponse: Codable {
    public let accessToken: String
    public let refreshToken: String
    public let user: User
    public let expiresAt: Date
    
    public init(
        accessToken: String,
        refreshToken: String,
        user: User,
        expiresAt: Date = Date().addingTimeInterval(7 * 24 * 60 * 60)
    ) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.user = user
        self.expiresAt = expiresAt
    }
}

/// Login Request Model
public struct LoginRequest: Codable {
    public let email: String
    public let password: String
    public let deviceId: String?
    
    public init(email: String, password: String, deviceId: String? = nil) {
        self.email = email
        self.password = password
        self.deviceId = deviceId
    }
}

/// Register Request Model
public struct RegisterRequest: Codable {
    public let email: String
    public let password: String
    public let name: String
    public let phone: String?
    public let deviceId: String?
    
    public init(
        email: String,
        password: String,
        name: String,
        phone: String? = nil,
        deviceId: String? = nil
    ) {
        self.email = email
        self.password = password
        self.name = name
        self.phone = phone
        self.deviceId = deviceId
    }
}

/// Auth Status
public enum AuthStatus: String, Codable {
    case initial
    case loading
    case authenticated
    case unauthenticated
    case kycPending
    case kycRejected
    case error
}

/// Auth State
public struct AuthState: Equatable {
    public var status: AuthStatus
    public var user: User?
    public var error: String?
    public var accessToken: String?
    public var refreshToken: String?
    
    public init(
        status: AuthStatus = .initial,
        user: User? = nil,
        error: String? = nil,
        accessToken: String? = nil,
        refreshToken: String? = nil
    ) {
        self.status = status
        self.user = user
        self.error = error
        self.accessToken = accessToken
        self.refreshToken = refreshToken
    }
    
    public var isAuthenticated: Bool {
        return status == .authenticated
    }
    
    public var isLoading: Bool {
        return status == .loading
    }
    
    public var isKycPending: Bool {
        return status == .kycPending
    }
    
    public var isKycRejected: Bool {
        return status == .kycRejected
    }
}