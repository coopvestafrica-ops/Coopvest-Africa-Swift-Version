import Foundation

// MARK: - Membership Status

public enum MembershipStatus: String, Codable {
    case active
    case pendingTermination = "pending_termination"
    case suspended
    case terminated
    case inactive
    
    public var displayName: String {
        switch self {
        case .active: return "Active"
        case .pendingTermination: return "Pending Termination"
        case .suspended: return "Suspended"
        case .terminated: return "Terminated"
        case .inactive: return "Inactive"
        }
    }
    
    public var colorHex: String {
        switch self {
        case .active: return "#4CAF50"
        case .pendingTermination: return "#FF9800"
        case .suspended: return "#F44336"
        case .terminated: return "#9C27B0"
        case .inactive: return "#9E9E9E"
        }
    }
}

// MARK: - Termination Exit Type

public enum TerminationExitType: String, Codable {
    case permanent
    case temporary
    
    public var displayName: String {
        switch self {
        case .permanent: return "Permanent"
        case .temporary: return "Temporary"
        }
    }
}

// MARK: - Termination Reason

public enum TerminationReason: String, Codable {
    case financialDifficulties = "financial_difficulties"
    case noLongerNeedsServices = "no_longer_needs_services"
    case relocating
    case foundAlternative = "found_alternative"
    case dissatisfied
    case personalReasons = "personal_reasons"
    case healthIssues = "health_issues"
    case employmentChange = "employment_change"
    case other
    
    public var displayName: String {
        switch self {
        case .financialDifficulties: return "Financial difficulties"
        case .noLongerNeedsServices: return "No longer need cooperative services"
        case .relocating: return "Relocating to another area"
        case .foundAlternative: return "Found alternative financial services"
        case .dissatisfied: return "Dissatisfied with services"
        case .personalReasons: return "Personal reasons"
        case .healthIssues: return "Health issues"
        case .employmentChange: return "Employment change"
        case .other: return "Other"
        }
    }
}

// MARK: - Termination Eligibility Status

public enum TerminationEligibilityStatus: String, Codable {
    case unknown
    case eligible
    case ineligible
    case checking
    case error
}

// MARK: - Termination Request

public struct TerminationRequest: Codable, Equatable, Identifiable {
    public let id: String
    public let userId: String
    public let reason: TerminationReason
    public let reasonDetails: String?
    public let exitType: TerminationExitType
    public let hasActiveLoan: Bool
    public let hasPendingRepayments: Bool
    public let hasActiveInvestments: Bool
    public let hasLockedSavings: Bool
    public let isGuarantorForActiveLoan: Bool
    public let status: String
    public let adminNotes: String?
    public let rejectionReason: String?
    public let requestedAt: Date
    public let reviewedAt: Date?
    public let effectiveDate: Date?
    public let createdAt: Date
    public let updatedAt: Date
    
    public init(
        id: String,
        userId: String,
        reason: TerminationReason,
        reasonDetails: String? = nil,
        exitType: TerminationExitType,
        hasActiveLoan: Bool = false,
        hasPendingRepayments: Bool = false,
        hasActiveInvestments: Bool = false,
        hasLockedSavings: Bool = false,
        isGuarantorForActiveLoan: Bool = false,
        status: String = "pending",
        adminNotes: String? = nil,
        rejectionReason: String? = nil,
        requestedAt: Date = Date(),
        reviewedAt: Date? = nil,
        effectiveDate: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.reason = reason
        self.reasonDetails = reasonDetails
        self.exitType = exitType
        self.hasActiveLoan = hasActiveLoan
        self.hasPendingRepayments = hasPendingRepayments
        self.hasActiveInvestments = hasActiveInvestments
        self.hasLockedSavings = hasLockedSavings
        self.isGuarantorForActiveLoan = isGuarantorForActiveLoan
        self.status = status
        self.adminNotes = adminNotes
        self.rejectionReason = rejectionReason
        self.requestedAt = requestedAt
        self.reviewedAt = reviewedAt
        self.effectiveDate = effectiveDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    public var isPending: Bool { status == "pending" }
    public var isApproved: Bool { status == "approved" }
    public var isRejected: Bool { status == "rejected" }
    public var isCancelled: Bool { status == "cancelled" }
    public var isEffective: Bool { status == "approved" && effectiveDate != nil }
}

// MARK: - Termination Eligibility

public struct TerminationEligibility: Codable, Equatable {
    public let status: TerminationEligibilityStatus
    public let hasOutstandingLoanBalance: Bool
    public let hasActiveRepaymentObligations: Bool
    public let hasActiveInvestments: Bool
    public let hasLockedSavings: Bool
    public let isGuarantorForActiveLoan: Bool
    public let isEligible: Bool
    public let eligibilityErrors: [String]
    public let eligibilityWarnings: [String]
    
    public init(
        status: TerminationEligibilityStatus = .unknown,
        hasOutstandingLoanBalance: Bool = false,
        hasActiveRepaymentObligations: Bool = false,
        hasActiveInvestments: Bool = false,
        hasLockedSavings: Bool = false,
        isGuarantorForActiveLoan: Bool = false,
        eligibilityErrors: [String] = [],
        eligibilityWarnings: [String] = []
    ) {
        self.status = status
        self.hasOutstandingLoanBalance = hasOutstandingLoanBalance
        self.hasActiveRepaymentObligations = hasActiveRepaymentObligations
        self.hasActiveInvestments = hasActiveInvestments
        self.hasLockedSavings = hasLockedSavings
        self.isGuarantorForActiveLoan = isGuarantorForActiveLoan
        self.isEligible = !hasOutstandingLoanBalance &&
                         !hasActiveRepaymentObligations &&
                         !hasActiveInvestments &&
                         !hasLockedSavings &&
                         !isGuarantorForActiveLoan
        self.eligibilityErrors = eligibilityErrors
        self.eligibilityWarnings = eligibilityWarnings
    }
    
    public static func create(
        status: TerminationEligibilityStatus,
        hasOutstandingLoanBalance: Bool,
        hasActiveRepaymentObligations: Bool,
        hasActiveInvestments: Bool,
        hasLockedSavings: Bool,
        isGuarantorForActiveLoan: Bool,
        eligibilityErrors: [String] = [],
        eligibilityWarnings: [String] = []
    ) -> TerminationEligibility {
        var errors = eligibilityErrors
        var warnings = eligibilityWarnings
        
        if hasOutstandingLoanBalance {
            errors.append("You have an outstanding loan balance that must be repaid.")
        }
        if hasActiveRepaymentObligations {
            errors.append("You have active repayment obligations that must be completed.")
        }
        if hasActiveInvestments {
            errors.append("You have active investments that must be liquidated or matured.")
        }
        if hasLockedSavings {
            errors.append("You have locked or restricted savings that are not accessible.")
        }
        if isGuarantorForActiveLoan {
            errors.append("You are registered as a guarantor for an active loan and cannot terminate until released.")
        }
        
        return TerminationEligibility(
            status: status,
            hasOutstandingLoanBalance: hasOutstandingLoanBalance,
            hasActiveRepaymentObligations: hasActiveRepaymentObligations,
            hasActiveInvestments: hasActiveInvestments,
            hasLockedSavings: hasLockedSavings,
            isGuarantorForActiveLoan: isGuarantorForActiveLoan,
            eligibilityErrors: errors,
            eligibilityWarnings: warnings
        )
    }
}

// MARK: - Termination Form Data

public struct TerminationFormData: Codable, Equatable {
    public let reason: TerminationReason
    public let reasonDetails: String?
    public let exitType: TerminationExitType
    public let acknowledgedFinancialObligations: Bool
    public let acknowledgedServiceTermination: Bool
    public let acknowledgedGuarantorObligations: Bool
    
    public init(
        reason: TerminationReason,
        reasonDetails: String? = nil,
        exitType: TerminationExitType,
        acknowledgedFinancialObligations: Bool = false,
        acknowledgedServiceTermination: Bool = false,
        acknowledgedGuarantorObligations: Bool = false
    ) {
        self.reason = reason
        self.reasonDetails = reasonDetails
        self.exitType = exitType
        self.acknowledgedFinancialObligations = acknowledgedFinancialObligations
        self.acknowledgedServiceTermination = acknowledgedServiceTermination
        self.acknowledgedGuarantorObligations = acknowledgedGuarantorObligations
    }
    
    public var isValid: Bool {
        return acknowledgedFinancialObligations &&
               acknowledgedServiceTermination &&
               acknowledgedGuarantorObligations
    }
}

// MARK: - Termination State

public struct TerminationState: Equatable {
    public var eligibility: TerminationEligibility?
    public var currentRequest: TerminationRequest?
    public var requestHistory: [TerminationRequest]
    public var error: String?
    public var isLoading: Bool
    public var isSubmitting: Bool
    public var formData: TerminationFormData?
    
    public init(
        eligibility: TerminationEligibility? = nil,
        currentRequest: TerminationRequest? = nil,
        requestHistory: [TerminationRequest] = [],
        error: String? = nil,
        isLoading: Bool = false,
        isSubmitting: Bool = false,
        formData: TerminationFormData? = nil
    ) {
        self.eligibility = eligibility
        self.currentRequest = currentRequest
        self.requestHistory = requestHistory
        self.error = error
        self.isLoading = isLoading
        self.isSubmitting = isSubmitting
        self.formData = formData
    }
    
    public var isChecking: Bool { isLoading }
    public var isSubmittingForm: Bool { isSubmitting }
    public var hasPendingRequest: Bool { currentRequest != nil && currentRequest!.isPending }
}