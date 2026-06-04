import Foundation

/// KYC Status
public enum KYCStatus: String, Codable {
    case pending
    case approved
    case rejected
    case expired
}

/// KYC Submission Model
public struct KYCSubmission: Codable {
    public let userId: String
    public let firstName: String
    public let lastName: String
    public let dateOfBirth: String
    public let gender: String
    public let address: String
    public let city: String
    public let state: String
    public let country: String
    public let occupation: String
    public let employerName: String
    public let employmentStatus: String
    public let monthlyIncome: Double?
    public let idType: String
    public let idNumber: String
    public let bankName: String
    public let accountNumber: String
    public let accountHolderName: String
    
    public init(
        userId: String,
        firstName: String,
        lastName: String,
        dateOfBirth: String,
        gender: String,
        address: String,
        city: String,
        state: String,
        country: String,
        occupation: String,
        employerName: String,
        employmentStatus: String,
        monthlyIncome: Double? = nil,
        idType: String,
        idNumber: String,
        bankName: String,
        accountNumber: String,
        accountHolderName: String
    ) {
        self.userId = userId
        self.firstName = firstName
        self.lastName = lastName
        self.dateOfBirth = dateOfBirth
        self.gender = gender
        self.address = address
        self.city = city
        self.state = state
        self.country = country
        self.occupation = occupation
        self.employerName = employerName
        self.employmentStatus = employmentStatus
        self.monthlyIncome = monthlyIncome
        self.idType = idType
        self.idNumber = idNumber
        self.bankName = bankName
        self.accountNumber = accountNumber
        self.accountHolderName = accountHolderName
    }
    
    public var toDictionary: [String: Any] {
        return [
            "user_id": userId,
            "first_name": firstName,
            "last_name": lastName,
            "date_of_birth": dateOfBirth,
            "gender": gender,
            "address": address,
            "city": city,
            "state": state,
            "country": country,
            "occupation": occupation,
            "employer_name": employerName,
            "employment_status": employmentStatus,
            "monthly_income": monthlyIncome ?? 0,
            "id_type": idType,
            "id_number": idNumber,
            "bank_name": bankName,
            "account_number": accountNumber,
            "account_holder_name": accountHolderName
        ]
    }
}

/// KYC Document Model
public struct KYCDocument: Codable, Identifiable {
    public let id: String
    public let userId: String
    public let type: String
    public let url: String
    public let status: String
    public let uploadedAt: Date
    public let verifiedAt: Date?
    
    public init(
        id: String,
        userId: String,
        type: String,
        url: String,
        status: String = "pending",
        uploadedAt: Date = Date(),
        verifiedAt: Date? = nil
    ) {
        self.id = id
        self.userId = userId
        self.type = type
        self.url = url
        self.status = status
        self.uploadedAt = uploadedAt
        self.verifiedAt = verifiedAt
    }
}

/// Document Type Enum
public enum DocumentType: String, CaseIterable {
    case nationalId = "national_id"
    case passport = "passport"
    case driversLicense = "drivers_license"
    case votersCard = "voters_card"
    case utilityBill = "utility_bill"
    case bankStatement = "bank_statement"
    
    public var displayName: String {
        switch self {
        case .nationalId: return "National ID"
        case .passport: return "Passport"
        case .driversLicense: return "Driver's License"
        case .votersCard: return "Voter's Card"
        case .utilityBill: return "Utility Bill"
        case .bankStatement: return "Bank Statement"
        }
    }
}

/// Employment Status Enum
public enum EmploymentStatus: String, CaseIterable {
    case employed = "employed"
    case selfEmployed = "self_employed"
    case businessOwner = "business_owner"
    case unemployed = "unemployed"
    case retired = "retired"
    case student = "student"
    
    public var displayName: String {
        switch self {
        case .employed: return "Employed"
        case .selfEmployed: return "Self-Employed"
        case .businessOwner: return "Business Owner"
        case .unemployed: return "Unemployed"
        case .retired: return "Retired"
        case .student: return "Student"
        }
    }
}

/// KYC Service
public class KYCService {
    private let apiClient: ApiClient
    
    public static let shared = KYCService()
    
    private init() {
        self.apiClient = ApiClient.shared
    }
    
    // MARK: - KYC Operations
    
    /// Submit KYC
    public func submitKYC(submission: KYCSubmission) async throws -> Bool {
        _ = try await apiClient.post("/kyc/submit", body: submission.toDictionary)
        return true
    }
    
    /// Get KYC status
    public func getKYCStatus() async throws -> KYCStatus {
        let response = try await apiClient.get("/kyc/status")
        
        if let dict = response as? [String: Any],
           let statusString = dict["status"] as? String {
            return KYCStatus(rawValue: statusString) ?? .pending
        }
        
        return .pending
    }
    
    /// Upload KYC document
    public func uploadDocument(type: DocumentType, fileData: Data, fileName: String) async throws -> KYCDocument {
        // In a real implementation, this would upload the file
        // For now, we'll return a mock document
        return KYCDocument(
            id: UUID().uuidString,
            userId: "",
            type: type.rawValue,
            url: "https://storage.example.com/documents/\(UUID().uuidString)",
            status: "pending"
        )
    }
    
    /// Get KYC documents
    public func getDocuments() async throws -> [KYCDocument] {
        let response = try await apiClient.get("/kyc/documents")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseDocument(from: $0) }
        }
        
        return []
    }
    
    // MARK: - Parsing
    
    private func parseDocument(from dict: [String: Any]) -> KYCDocument {
        return KYCDocument(
            id: dict["id"] as? String ?? "",
            userId: dict["user_id"] as? String ?? "",
            type: dict["type"] as? String ?? "",
            url: dict["url"] as? String ?? "",
            status: dict["status"] as? String ?? "pending",
            uploadedAt: parseDate(dict["uploaded_at"]),
            verifiedAt: parseOptionalDate(dict["verified_at"])
        )
    }
    
    private func parseDate(_ value: Any?) -> Date {
        if let string = value as? String {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = formatter.date(from: string) {
                return date
            }
        }
        return Date()
    }
    
    private func parseOptionalDate(_ value: Any?) -> Date? {
        if let string = value as? String {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            return formatter.date(from: string)
        }
        return nil
    }
}