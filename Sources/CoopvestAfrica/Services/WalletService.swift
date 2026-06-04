import Foundation

/// Wallet Service
public class WalletService {
    private let apiClient: ApiClient
    
    public static let shared = WalletService()
    
    private init() {
        self.apiClient = ApiClient.shared
    }
    
    // MARK: - Wallet Operations
    
    /// Get wallet for the current user
    public func getWallet() async throws -> Wallet {
        let response = try await apiClient.get("/wallet")
        
        if let dict = response as? [String: Any] {
            return parseWallet(from: dict)
        }
        
        throw ServerException(message: "Failed to get wallet")
    }
    
    /// Get transaction history
    public func getTransactions(limit: Int = 50, offset: Int = 0) async throws -> [Transaction] {
        let params: [String: Any] = ["limit": limit, "offset": offset]
        let response = try await apiClient.get("/wallet/transactions", queryParameters: params)
        
        if let array = response as? [[String: Any]] {
            return array.map { parseTransaction(from: $0) }
        }
        
        return []
    }
    
    /// Make a contribution
    public func makeContribution(amount: Double, paymentMethod: String? = nil) async throws -> Transaction {
        var body: [String: Any] = ["amount": amount]
        if let method = paymentMethod {
            body["payment_method"] = method
        }
        
        let response = try await apiClient.post("/wallet/contribute", body: body)
        
        if let dict = response as? [String: Any] {
            return parseTransaction(from: dict)
        }
        
        throw ServerException(message: "Failed to make contribution")
    }
    
    /// Request withdrawal
    public func requestWithdrawal(amount: Double, bankAccount: String? = nil) async throws -> Transaction {
        var body: [String: Any] = ["amount": amount]
        if let account = bankAccount {
            body["bank_account"] = account
        }
        
        let response = try await apiClient.post("/wallet/withdraw", body: body)
        
        if let dict = response as? [String: Any] {
            return parseTransaction(from: dict)
        }
        
        throw ServerException(message: "Failed to request withdrawal")
    }
    
    // MARK: - Savings Goals
    
    /// Get savings goals
    public func getSavingsGoals() async throws -> [SavingsGoal] {
        let response = try await apiClient.get("/savings-goals")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseSavingsGoal(from: $0) }
        }
        
        return []
    }
    
    /// Create a savings goal
    public func createSavingsGoal(
        name: String,
        targetAmount: Double,
        monthlyContribution: Double,
        targetDate: Date,
        description: String? = nil
    ) async throws -> SavingsGoal {
        var body: [String: Any] = [
            "name": name,
            "target_amount": targetAmount,
            "monthly_contribution": monthlyContribution,
            "target_date": ISO8601DateFormatter().string(from: targetDate)
        ]
        
        if let desc = description {
            body["description"] = desc
        }
        
        let response = try await apiClient.post("/savings-goals", body: body)
        
        if let dict = response as? [String: Any] {
            return parseSavingsGoal(from: dict)
        }
        
        throw ServerException(message: "Failed to create savings goal")
    }
    
    /// Add to savings goal
    public func addToSavingsGoal(goalId: String, amount: Double) async throws -> SavingsGoal {
        let body: [String: Any] = ["amount": amount]
        let response = try await apiClient.post("/savings-goals/\(goalId)/add", body: body)
        
        if let dict = response as? [String: Any] {
            return parseSavingsGoal(from: dict)
        }
        
        throw ServerException(message: "Failed to add to savings goal")
    }
    
    /// Cancel savings goal
    public func cancelSavingsGoal(goalId: String) async throws {
        _ = try await apiClient.delete("/savings-goals/\(goalId)")
    }
    
    // MARK: - Contributions
    
    /// Get contributions
    public func getContributions(limit: Int = 50) async throws -> [Contribution] {
        let params: [String: Any] = ["limit": limit]
        let response = try await apiClient.get("/contributions", queryParameters: params)
        
        if let array = response as? [[String: Any]] {
            return array.map { parseContribution(from: $0) }
        }
        
        return []
    }
    
    /// Get monthly contribution summary
    public func getMonthlyContributions() async throws -> [String: Double] {
        let response = try await apiClient.get("/contributions/monthly-summary")
        
        if let dict = response as? [String: Any] {
            var result: [String: Double] = [:]
            for (key, value) in dict {
                if let doubleValue = value as? Double {
                    result[key] = doubleValue
                }
            }
            return result
        }
        
        return [:]
    }
    
    // MARK: - Statement Download
    
    /// Generate statement
    public func generateStatement(from: Date, to: Date) async throws -> String {
        let params: [String: Any] = [
            "from": ISO8601DateFormatter().string(from: from),
            "to": ISO8601DateFormatter().string(from: to)
        ]
        
        let response = try await apiClient.get("/wallet/statement", queryParameters: params)
        
        if let dict = response as? [String: Any],
           let url = dict["url"] as? String {
            return url
        }
        
        throw ServerException(message: "Failed to generate statement")
    }
    
    // MARK: - Private Parsing Methods
    
    private func parseWallet(from dict: [String: Any]) -> Wallet {
        return Wallet(
            id: dict["id"] as? String ?? "",
            userId: dict["user_id"] as? String ?? "",
            balance: (dict["balance"] as? Double) ?? (dict["balance"] as? Int).map { Double($0) } ?? 0,
            totalContributions: (dict["total_contributions"] as? Double) ?? (dict["total_contributions"] as? Int).map { Double($0) } ?? 0,
            totalSavings: (dict["total_savings"] as? Double) ?? (dict["total_savings"] as? Int).map { Double($0) } ?? 0,
            pendingContributions: (dict["pending_contributions"] as? Double) ?? (dict["pending_contributions"] as? Int).map { Double($0) } ?? 0,
            availableForWithdrawal: (dict["available_for_withdrawal"] as? Double) ?? (dict["available_for_withdrawal"] as? Int).map { Double($0) } ?? 0,
            updatedAt: parseDate(dict["updated_at"])
        )
    }
    
    private func parseTransaction(from dict: [String: Any]) -> Transaction {
        return Transaction(
            id: dict["id"] as? String ?? "",
            walletId: dict["wallet_id"] as? String ?? "",
            type: dict["type"] as? String ?? "credit",
            amount: (dict["amount"] as? Double) ?? (dict["amount"] as? Int).map { Double($0) } ?? 0,
            status: dict["status"] as? String ?? "completed",
            description: dict["description"] as? String,
            referenceId: dict["reference_id"] as? String ?? dict["reference"] as? String,
            createdAt: parseDate(dict["created_at"]),
            updatedAt: parseDate(dict["updated_at"])
        )
    }
    
    private func parseSavingsGoal(from dict: [String: Any]) -> SavingsGoal {
        return SavingsGoal(
            id: dict["id"] as? String ?? "",
            userId: dict["user_id"] as? String ?? "",
            walletId: dict["wallet_id"] as? String ?? "",
            name: dict["name"] as? String ?? "",
            goalDescription: dict["description"] as? String,
            targetAmount: (dict["target_amount"] as? Double) ?? (dict["target_amount"] as? Int).map { Double($0) } ?? 0,
            currentAmount: (dict["current_amount"] as? Double) ?? (dict["current_amount"] as? Int).map { Double($0) } ?? 0,
            monthlyContribution: (dict["monthly_contribution"] as? Double) ?? (dict["monthly_contribution"] as? Int).map { Double($0) } ?? 0,
            targetDate: parseDate(dict["target_date"]),
            createdAt: parseDate(dict["created_at"]),
            status: dict["status"] as? String ?? "active"
        )
    }
    
    private func parseContribution(from dict: [String: Any]) -> Contribution {
        return Contribution(
            id: dict["id"] as? String ?? "",
            walletId: dict["wallet_id"] as? String ?? "",
            amount: (dict["amount"] as? Double) ?? (dict["amount"] as? Int).map { Double($0) } ?? 0,
            status: dict["status"] as? String ?? "pending",
            paymentMethod: dict["payment_method"] as? String,
            dueDate: parseDate(dict["due_date"]),
            completedAt: parseOptionalDate(dict["completed_at"]),
            createdAt: parseDate(dict["created_at"])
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