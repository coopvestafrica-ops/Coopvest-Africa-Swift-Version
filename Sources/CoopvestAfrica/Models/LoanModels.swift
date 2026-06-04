import Foundation

/// Loan Model
public struct Loan: Codable, Equatable, Identifiable {
    public let id: String
    public let userId: String
    public let type: String
    public let amount: Double
    public let tenure: Int
    public let interestRate: Double
    public let monthlyRepayment: Double
    public let totalRepayment: Double
    public let status: String
    public let purpose: String?
    public let guarantorsAccepted: Int
    public let guarantorsRequired: Int
    public let createdAt: Date
    public let updatedAt: Date
    public let approvedAt: Date?
    public let disbursedAt: Date?
    
    public init(
        id: String,
        userId: String,
        type: String = "Personal Loan",
        amount: Double,
        tenure: Int = 12,
        interestRate: Double = 0,
        monthlyRepayment: Double = 0,
        totalRepayment: Double = 0,
        status: String = "pending",
        purpose: String? = nil,
        guarantorsAccepted: Int = 0,
        guarantorsRequired: Int = 3,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        approvedAt: Date? = nil,
        disbursedAt: Date? = nil
    ) {
        self.id = id
        self.userId = userId
        self.type = type
        self.amount = amount
        self.tenure = tenure
        self.interestRate = interestRate
        self.monthlyRepayment = monthlyRepayment
        self.totalRepayment = totalRepayment
        self.status = status
        self.purpose = purpose
        self.guarantorsAccepted = guarantorsAccepted
        self.guarantorsRequired = guarantorsRequired
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.approvedAt = approvedAt
        self.disbursedAt = disbursedAt
    }
    
    public var nextRepaymentDate: Date? {
        guard let disbursedAt = disbursedAt else { return nil }
        return disbursedAt.addingTimeInterval(30 * 24 * 60 * 60)
    }
}

/// Guarantor Model
public struct Guarantor: Codable, Equatable, Identifiable {
    public let id: String
    public let loanId: String
    public let guarantorId: String
    public let guarantorName: String
    public let guarantorPhone: String?
    public let status: String
    public let acceptedAt: Date?
    public let createdAt: Date
    
    public init(
        id: String,
        loanId: String,
        guarantorId: String,
        guarantorName: String,
        guarantorPhone: String? = nil,
        status: String = "pending",
        acceptedAt: Date? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.loanId = loanId
        self.guarantorId = guarantorId
        self.guarantorName = guarantorName
        self.guarantorPhone = guarantorPhone
        self.status = status
        self.acceptedAt = acceptedAt
        self.createdAt = createdAt
    }
}

/// Loan Application Model
public struct LoanApplication: Codable {
    public let amount: Double
    public let tenure: Int
    public let purpose: String?
    
    public init(amount: Double, tenure: Int, purpose: String? = nil) {
        self.amount = amount
        self.tenure = tenure
        self.purpose = purpose
    }
}

/// Loan Status Enum
public enum LoanStatus: String, Codable {
    case initial
    case loading
    case loaded
    case error
}

/// Loan Types
public enum LoanType: String, CaseIterable {
    case quickLoan = "Quick Loan"
    case emergencyLoan = "Emergency Loan"
    case schoolFeeLoan = "School Fee Loan"
    case equipmentLoan = "Equipment Loan"
    case businessLoan = "Business Loan"
    case housingLoan = "Housing Loan"
    
    public var displayName: String {
        return rawValue
    }
    
    public var minimumAmount: Double {
        switch self {
        case .quickLoan: return 10_000
        case .emergencyLoan: return 20_000
        case .schoolFeeLoan: return 50_000
        case .equipmentLoan: return 100_000
        case .businessLoan: return 200_000
        case .housingLoan: return 500_000
        }
    }
}

/// Loans State
public struct LoansState: Equatable {
    public var status: LoanStatus
    public var loans: [Loan]
    public var selectedLoan: Loan?
    public var guarantors: [Guarantor]
    public var error: String?
    
    public init(
        status: LoanStatus = .initial,
        loans: [Loan] = [],
        selectedLoan: Loan? = nil,
        guarantors: [Guarantor] = [],
        error: String? = nil
    ) {
        self.status = status
        self.loans = loans
        self.selectedLoan = selectedLoan
        self.guarantors = guarantors
        self.error = error
    }
    
    public var isLoading: Bool {
        return status == .loading
    }
    
    public var isLoaded: Bool {
        return status == .loaded
    }
}