import Foundation

/// Wallet Model
public struct Wallet: Codable, Equatable, Identifiable {
    public let id: String
    public let userId: String
    public let balance: Double
    public let totalContributions: Double
    public let totalSavings: Double
    public let pendingContributions: Double
    public let availableForWithdrawal: Double
    public let updatedAt: Date
    
    public init(
        id: String,
        userId: String,
        balance: Double,
        totalContributions: Double,
        totalSavings: Double,
        pendingContributions: Double,
        availableForWithdrawal: Double,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.balance = balance
        self.totalContributions = totalContributions
        self.totalSavings = totalSavings
        self.pendingContributions = pendingContributions
        self.availableForWithdrawal = availableForWithdrawal
        self.updatedAt = updatedAt
    }
    
    public var formattedBalance: String {
        return "₦\(String(format: "%.2f", balance))"
    }
}

/// Transaction Model
public struct Transaction: Codable, Equatable, Identifiable {
    public let id: String
    public let walletId: String
    public let type: String
    public let amount: Double
    public let status: String
    public let description: String?
    public let referenceId: String?
    public let createdAt: Date
    public let updatedAt: Date
    
    public init(
        id: String,
        walletId: String,
        type: String = "credit",
        amount: Double,
        status: String = "completed",
        description: String? = nil,
        referenceId: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.walletId = walletId
        self.type = type
        self.amount = amount
        self.status = status
        self.description = description
        self.referenceId = referenceId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    public var isCredit: Bool {
        return type == "credit" || type == "contribution"
    }
    
    public var formattedAmount: String {
        let prefix = isCredit ? "+" : "-"
        return "\(prefix)₦\(String(format: "%.2f", amount))"
    }
}

/// Transaction Type Enum
public enum TransactionType: String, CaseIterable {
    case contribution
    case withdrawal
    case interest
    case loanRepayment = "loan_repayment"
    case loanDisbursement = "loan_disbursement"
    case refund
    case fee
    
    public var displayName: String {
        switch self {
        case .contribution: return "Contribution"
        case .withdrawal: return "Withdrawal"
        case .interest: return "Interest"
        case .loanRepayment: return "Loan Repayment"
        case .loanDisbursement: return "Loan Disbursement"
        case .refund: return "Refund"
        case .fee: return "Fee"
        }
    }
}

/// Contribution Model
public struct Contribution: Codable, Equatable, Identifiable {
    public let id: String
    public let walletId: String
    public let amount: Double
    public let status: String
    public let paymentMethod: String?
    public let dueDate: Date
    public let completedAt: Date?
    public let createdAt: Date
    
    public init(
        id: String,
        walletId: String,
        amount: Double,
        status: String = "pending",
        paymentMethod: String? = nil,
        dueDate: Date,
        completedAt: Date? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.walletId = walletId
        self.amount = amount
        self.status = status
        self.paymentMethod = paymentMethod
        self.dueDate = dueDate
        self.completedAt = completedAt
        self.createdAt = createdAt
    }
    
    public var isPending: Bool {
        return status == "pending"
    }
    
    public var isCompleted: Bool {
        return status == "completed"
    }
}

/// Savings Goal Model
public struct SavingsGoal: Codable, Equatable, Identifiable {
    public let id: String
    public let userId: String
    public let walletId: String
    public let name: String
    public let goalDescription: String?
    public let targetAmount: Double
    public let currentAmount: Double
    public let monthlyContribution: Double
    public let targetDate: Date
    public let createdAt: Date
    public let status: String
    
    public init(
        id: String,
        userId: String,
        walletId: String,
        name: String,
        goalDescription: String? = nil,
        targetAmount: Double,
        currentAmount: Double = 0,
        monthlyContribution: Double,
        targetDate: Date,
        createdAt: Date = Date(),
        status: String = "active"
    ) {
        self.id = id
        self.userId = userId
        self.walletId = walletId
        self.name = name
        self.goalDescription = goalDescription
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.monthlyContribution = monthlyContribution
        self.targetDate = targetDate
        self.createdAt = createdAt
        self.status = status
    }
    
    public var progressPercentage: Double {
        guard targetAmount > 0 else { return 0 }
        return min((currentAmount / targetAmount) * 100, 100)
    }
    
    public var remainingAmount: Double {
        return max(targetAmount - currentAmount, 0)
    }
    
    public var monthsRemaining: Int {
        let now = Date()
        guard targetDate > now else { return 0 }
        return Int(targetDate.timeIntervalSince(now) / (30 * 24 * 60 * 60))
    }
    
    public var isCompleted: Bool {
        return currentAmount >= targetAmount
    }
}

/// Wallet Status Enum
public enum WalletStatus: String, Codable {
    case initial
    case loading
    case loaded
    case error
}

/// Wallet State
public struct WalletState: Equatable {
    public var status: WalletStatus
    public var wallet: Wallet?
    public var transactions: [Transaction]
    public var contributions: [Contribution]
    public var savingsGoals: [SavingsGoal]
    public var error: String?
    
    public init(
        status: WalletStatus = .initial,
        wallet: Wallet? = nil,
        transactions: [Transaction] = [],
        contributions: [Contribution] = [],
        savingsGoals: [SavingsGoal] = [],
        error: String? = nil
    ) {
        self.status = status
        self.wallet = wallet
        self.transactions = transactions
        self.contributions = contributions
        self.savingsGoals = savingsGoals
        self.error = error
    }
    
    public var isLoading: Bool {
        return status == .loading
    }
    
    public var isLoaded: Bool {
        return status == .loaded
    }
}