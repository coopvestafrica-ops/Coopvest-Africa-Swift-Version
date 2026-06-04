import Foundation

/// Loan Service
public class LoanService {
    private let apiClient: ApiClient
    
    public static let shared = LoanService()
    
    private init() {
        self.apiClient = ApiClient.shared
    }
    
    // MARK: - Loan Operations
    
    /// Get all loans for the current user
    public func getLoans() async throws -> [Loan] {
        let response = try await apiClient.get("/loans")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseLoan(from: $0) }
        }
        
        return []
    }
    
    /// Get a specific loan by ID
    public func getLoan(id: String) async throws -> Loan {
        let response = try await apiClient.get("/loans/\(id)")
        
        if let dict = response as? [String: Any] {
            return parseLoan(from: dict)
        }
        
        throw ServerException(message: "Failed to get loan")
    }
    
    /// Apply for a new loan
    public func applyForLoan(amount: Double, tenure: Int, purpose: String?, type: String = "Personal Loan") async throws -> Loan {
        var body: [String: Any] = [
            "amount": amount,
            "tenure": tenure,
            "type": type
        ]
        
        if let purpose = purpose {
            body["purpose"] = purpose
        }
        
        let response = try await apiClient.post("/loans", body: body)
        
        if let dict = response as? [String: Any] {
            return parseLoan(from: dict)
        }
        
        throw ServerException(message: "Failed to create loan")
    }
    
    /// Cancel a loan application
    public func cancelLoan(id: String) async throws {
        _ = try await apiClient.delete("/loans/\(id)")
    }
    
    // MARK: - Guarantor Operations
    
    /// Get guarantors for a loan
    public func getGuarantors(loanId: String) async throws -> [Guarantor] {
        let response = try await apiClient.get("/loans/\(loanId)/guarantors")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseGuarantor(from: $0) }
        }
        
        return []
    }
    
    /// Verify guarantor by scanning QR code
    public func verifyGuarantor(loanId: String, guarantorToken: String) async throws -> Guarantor {
        let body: [String: Any] = ["token": guarantorToken]
        let response = try await apiClient.post("/loans/\(loanId)/verify-guarantor", body: body)
        
        if let dict = response as? [String: Any] {
            return parseGuarantor(from: dict)
        }
        
        throw ServerException(message: "Failed to verify guarantor")
    }
    
    /// Accept guarantor request
    public func acceptGuarantorRequest(loanId: String) async throws -> Guarantor {
        let response = try await apiClient.post("/loans/\(loanId)/guarantors/accept", body: nil)
        
        if let dict = response as? [String: Any] {
            return parseGuarantor(from: dict)
        }
        
        throw ServerException(message: "Failed to accept guarantor request")
    }
    
    /// Decline guarantor request
    public func declineGuarantorRequest(loanId: String, reason: String? = nil) async throws {
        var body: [String: Any] = [:]
        if let reason = reason {
            body["reason"] = reason
        }
        _ = try await apiClient.post("/loans/\(loanId)/guarantors/decline", body: body.isEmpty ? nil : body)
    }
    
    /// Get pending guarantor requests for the current user
    public func getPendingGuarantorRequests() async throws -> [Guarantor] {
        let response = try await apiClient.get("/guarantor-requests/pending")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseGuarantor(from: $0) }
        }
        
        return []
    }
    
    // MARK: - Loan Eligibility
    
    /// Calculate loan eligibility
    public func calculateEligibility() async throws -> LoanEligibility {
        let response = try await apiClient.get("/loans/eligibility")
        
        if let dict = response as? [String: Any] {
            return LoanEligibility(
                maxAmount: dict["max_amount"] as? Double ?? 0,
                eligibleTenures: dict["eligible_tenures"] as? [Int] ?? [3, 6, 12],
                interestRate: dict["interest_rate"] as? Double ?? 10,
                requirements: dict["requirements"] as? [String] ?? [],
                message: dict["message"] as? String ?? ""
            )
        }
        
        throw ServerException(message: "Failed to calculate eligibility")
    }
    
    // MARK: - Rollover Operations
    
    /// Check rollover eligibility
    public func checkRolloverEligibility(loanId: String) async throws -> RolloverEligibility {
        let response = try await apiClient.get("/loans/\(loanId)/rollover/eligibility")
        
        if let dict = response as? [String: Any] {
            return RolloverEligibility(
                eligible: dict["eligible"] as? Bool ?? false,
                currentBalance: dict["current_balance"] as? Double ?? 0,
                monthlyRepayment: dict["monthly_repayment"] as? Double ?? 0,
                newMonthlyRepayment: dict["new_monthly_repayment"] as? Double ?? 0,
                extendedTenure: dict["extended_tenure"] as? Int ?? 0,
                additionalInterest: dict["additional_interest"] as? Double ?? 0,
                message: dict["message"] as? String ?? ""
            )
        }
        
        return RolloverEligibility(
            eligible: false,
            currentBalance: 0,
            monthlyRepayment: 0,
            newMonthlyRepayment: 0,
            extendedTenure: 0,
            additionalInterest: 0,
            message: "Unable to check rollover eligibility"
        )
    }
    
    /// Request rollover
    public func requestRollover(loanId: String) async throws {
        _ = try await apiClient.post("/loans/\(loanId)/rollover", body: nil)
    }
    
    // MARK: - Private Parsing Methods
    
    private func parseLoan(from dict: [String: Any]) -> Loan {
        return Loan(
            id: dict["id"] as? String ?? "",
            userId: dict["user_id"] as? String ?? "",
            type: dict["type"] as? String ?? dict["loanType"] as? String ?? "Personal Loan",
            amount: (dict["amount"] as? Double) ?? (dict["amount"] as? Int).map { Double($0) } ?? 0,
            tenure: dict["tenure"] as? Int ?? 12,
            interestRate: (dict["interest_rate"] as? Double) ?? (dict["interest_rate"] as? Int).map { Double($0) } ?? 0,
            monthlyRepayment: (dict["monthly_repayment"] as? Double) ?? (dict["monthly_repayment"] as? Int).map { Double($0) } ?? 0,
            totalRepayment: (dict["total_repayment"] as? Double) ?? (dict["total_repayment"] as? Int).map { Double($0) } ?? 0,
            status: dict["status"] as? String ?? "pending",
            purpose: dict["purpose"] as? String,
            guarantorsAccepted: dict["guarantors_accepted"] as? Int ?? 0,
            guarantorsRequired: dict["guarantors_required"] as? Int ?? 3,
            createdAt: parseDate(dict["created_at"]),
            updatedAt: parseDate(dict["updated_at"]),
            approvedAt: parseOptionalDate(dict["approved_at"]),
            disbursedAt: parseOptionalDate(dict["disbursed_at"])
        )
    }
    
    private func parseGuarantor(from dict: [String: Any]) -> Guarantor {
        return Guarantor(
            id: dict["id"] as? String ?? "",
            loanId: dict["loan_id"] as? String ?? "",
            guarantorId: dict["guarantor_id"] as? String ?? "",
            guarantorName: dict["guarantor_name"] as? String ?? "",
            guarantorPhone: dict["guarantor_phone"] as? String,
            status: dict["status"] as? String ?? "pending",
            acceptedAt: parseOptionalDate(dict["accepted_at"]),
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

/// Loan Eligibility Model
public struct LoanEligibility {
    public let maxAmount: Double
    public let eligibleTenures: [Int]
    public let interestRate: Double
    public let requirements: [String]
    public let message: String
    
    public init(
        maxAmount: Double,
        eligibleTenures: [Int],
        interestRate: Double,
        requirements: [String],
        message: String
    ) {
        self.maxAmount = maxAmount
        self.eligibleTenures = eligibleTenures
        self.interestRate = interestRate
        self.requirements = requirements
        self.message = message
    }
}

/// Rollover Eligibility Model
public struct RolloverEligibility {
    public let eligible: Bool
    public let currentBalance: Double
    public let monthlyRepayment: Double
    public let newMonthlyRepayment: Double
    public let extendedTenure: Int
    public let additionalInterest: Double
    public let message: String
    
    public init(
        eligible: Bool,
        currentBalance: Double,
        monthlyRepayment: Double,
        newMonthlyRepayment: Double,
        extendedTenure: Int,
        additionalInterest: Double,
        message: String
    ) {
        self.eligible = eligible
        self.currentBalance = currentBalance
        self.monthlyRepayment = monthlyRepayment
        self.newMonthlyRepayment = newMonthlyRepayment
        self.extendedTenure = extendedTenure
        self.additionalInterest = additionalInterest
        self.message = message
    }
}