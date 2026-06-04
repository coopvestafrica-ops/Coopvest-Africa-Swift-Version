import Foundation

// MARK: - Rollover Status Enum

public enum RolloverStatus: String, Codable {
    case initial
    case checkingEligibility = "checking_eligibility"
    case pending
    case awaitingAdminApproval = "awaiting_admin_approval"
    case approved
    case rejected
    case completed
    case cancelled
    case failed
}

// MARK: - Guarantor Consent Status Enum

public enum GuarantorConsentStatus: String, Codable {
    case pending
    case invited
    case accepted
    case declined
    case expired
}

// MARK: - Rollover Eligibility Status

public enum RolloverEligibilityStatus: String, Codable {
    case unknown
    case eligible
    case ineligible
    case checking
    case error
}

// MARK: - Loan Rollover Model

public struct LoanRollover: Codable, Equatable, Identifiable {
    public let id: String
    public let originalLoanId: String
    public let newLoanId: String?
    public let memberId: String
    public let memberName: String
    public let memberPhone: String
    
    // Financial Details
    public let originalPrincipal: Double
    public let outstandingBalance: Double
    public let totalRepaid: Double
    public let repaymentPercentage: Double
    
    // New Loan Details
    public let newTenure: Int
    public let newInterestRate: Double
    public let newMonthlyRepayment: Double
    public let newTotalRepayment: Double
    
    // Status Tracking
    public let status: RolloverStatus
    public let statusReason: String?
    
    // Timestamps
    public let requestedAt: Date
    public let guarantorConsentDeadline: Date?
    public let approvedAt: Date?
    public let rejectedAt: Date?
    public let completedAt: Date?
    public let cancelledAt: Date?
    
    // Metadata
    public let adminNotes: String?
    public let rejectionReason: String?
    public let createdAt: Date
    public let updatedAt: Date
    
    public init(
        id: String,
        originalLoanId: String,
        newLoanId: String? = nil,
        memberId: String,
        memberName: String,
        memberPhone: String,
        originalPrincipal: Double,
        outstandingBalance: Double,
        totalRepaid: Double,
        repaymentPercentage: Double,
        newTenure: Int,
        newInterestRate: Double,
        newMonthlyRepayment: Double,
        newTotalRepayment: Double,
        status: RolloverStatus = .pending,
        statusReason: String? = nil,
        requestedAt: Date = Date(),
        guarantorConsentDeadline: Date? = nil,
        approvedAt: Date? = nil,
        rejectedAt: Date? = nil,
        completedAt: Date? = nil,
        cancelledAt: Date? = nil,
        adminNotes: String? = nil,
        rejectionReason: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.originalLoanId = originalLoanId
        self.newLoanId = newLoanId
        self.memberId = memberId
        self.memberName = memberName
        self.memberPhone = memberPhone
        self.originalPrincipal = originalPrincipal
        self.outstandingBalance = outstandingBalance
        self.totalRepaid = totalRepaid
        self.repaymentPercentage = repaymentPercentage
        self.newTenure = newTenure
        self.newInterestRate = newInterestRate
        self.newMonthlyRepayment = newMonthlyRepayment
        self.newTotalRepayment = newTotalRepayment
        self.status = status
        self.statusReason = statusReason
        self.requestedAt = requestedAt
        self.guarantorConsentDeadline = guarantorConsentDeadline
        self.approvedAt = approvedAt
        self.rejectedAt = rejectedAt
        self.completedAt = completedAt
        self.cancelledAt = cancelledAt
        self.adminNotes = adminNotes
        self.rejectionReason = rejectionReason
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    public var isEligible: Bool {
        return repaymentPercentage >= 50 && status == .pending
    }
}

// MARK: - Rollover Guarantor Model

public struct RolloverGuarantor: Codable, Equatable, Identifiable {
    public let id: String
    public let rolloverId: String
    public let guarantorId: String
    public let guarantorName: String
    public let guarantorPhone: String
    public let status: GuarantorConsentStatus
    public let declineReason: String?
    public let invitedAt: Date?
    public let respondedAt: Date?
    public let createdAt: Date
    public let updatedAt: Date
    
    public init(
        id: String,
        rolloverId: String,
        guarantorId: String,
        guarantorName: String,
        guarantorPhone: String,
        status: GuarantorConsentStatus = .pending,
        declineReason: String? = nil,
        invitedAt: Date? = nil,
        respondedAt: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.rolloverId = rolloverId
        self.guarantorId = guarantorId
        self.guarantorName = guarantorName
        self.guarantorPhone = guarantorPhone
        self.status = status
        self.declineReason = declineReason
        self.invitedAt = invitedAt
        self.respondedAt = respondedAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Rollover Eligibility Model

public struct RolloverEligibility: Codable, Equatable {
    public let status: RolloverEligibilityStatus
    public let hasMinimum50PercentRepayment: Bool
    public let hasConsistentSavings: Bool
    public let eligibilityErrors: [String]
    public let eligibilityWarnings: [String]
    public let repaymentPercentage: Double
    public let consecutiveSavingsMonths: Int
    
    public var isEligible: Bool {
        return hasMinimum50PercentRepayment && hasConsistentSavings
    }
    
    public init(
        status: RolloverEligibilityStatus = .unknown,
        hasMinimum50PercentRepayment: Bool = false,
        hasConsistentSavings: Bool = false,
        eligibilityErrors: [String] = [],
        eligibilityWarnings: [String] = [],
        repaymentPercentage: Double = 0,
        consecutiveSavingsMonths: Int = 0
    ) {
        self.status = status
        self.hasMinimum50PercentRepayment = hasMinimum50PercentRepayment
        self.hasConsistentSavings = hasConsistentSavings
        self.eligibilityErrors = eligibilityErrors
        self.eligibilityWarnings = eligibilityWarnings
        self.repaymentPercentage = repaymentPercentage
        self.consecutiveSavingsMonths = consecutiveSavingsMonths
    }
}

// MARK: - Rollover State

public struct RolloverState: Equatable {
    public var status: RolloverStatus
    public var currentRollover: LoanRollover?
    public var rolloverHistory: [LoanRollover]
    public var eligibility: RolloverEligibility?
    public var guarantors: [RolloverGuarantor]
    public var selectedGuarantors: [RolloverGuarantor]
    public var newTenure: Int?
    public var error: String?
    public var isLoading: Bool
    
    public init(
        status: RolloverStatus = .initial,
        currentRollover: LoanRollover? = nil,
        rolloverHistory: [LoanRollover] = [],
        eligibility: RolloverEligibility? = nil,
        guarantors: [RolloverGuarantor] = [],
        selectedGuarantors: [RolloverGuarantor] = [],
        newTenure: Int? = nil,
        error: String? = nil,
        isLoading: Bool = false
    ) {
        self.status = status
        self.currentRollover = currentRollover
        self.rolloverHistory = rolloverHistory
        self.eligibility = eligibility
        self.guarantors = guarantors
        self.selectedGuarantors = selectedGuarantors
        self.newTenure = newTenure
        self.error = error
        self.isLoading = isLoading
    }
    
    public var isChecking: Bool {
        return isLoading || status == .initial
    }
    
    public var isProcessing: Bool {
        return isLoading || status == .pending || status == .awaitingAdminApproval
    }
}

// MARK: - Guarantor Consent Result

public struct GuarantorConsentResult: Codable, Equatable {
    public let success: Bool
    public let message: String
    public let guarantor: RolloverGuarantor?
    public let acceptedCount: Int
    public let declinedCount: Int
    public let allConsented: Bool
    
    public init(
        success: Bool,
        message: String,
        guarantor: RolloverGuarantor? = nil,
        acceptedCount: Int = 0,
        declinedCount: Int = 0,
        allConsented: Bool = false
    ) {
        self.success = success
        self.message = message
        self.guarantor = guarantor
        self.acceptedCount = acceptedCount
        self.declinedCount = declinedCount
        self.allConsented = allConsented
    }
}

// MARK: - Guarantor Replace Result

public struct GuarantorReplaceResult: Codable, Equatable {
    public let success: Bool
    public let message: String
    public let newGuarantor: RolloverGuarantor?
    public let guarantors: [RolloverGuarantor]
    
    public init(
        success: Bool,
        message: String,
        newGuarantor: RolloverGuarantor? = nil,
        guarantors: [RolloverGuarantor] = []
    ) {
        self.success = success
        self.message = message
        self.newGuarantor = newGuarantor
        self.guarantors = guarantors
    }
}