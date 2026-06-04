import Foundation

/// Rollover Service
public class RolloverService {
    private let apiClient: ApiClient
    
    public static let shared = RolloverService()
    
    private init() {
        self.apiClient = ApiClient.shared
    }
    
    // MARK: - Rollover Operations
    
    /// Check if a loan is eligible for rollover
    public func checkEligibility(loanId: String) async throws -> RolloverEligibility {
        let response = try await apiClient.get("/rollovers/\(loanId)/eligibility")
        
        if let dict = response as? [String: Any] {
            return parseEligibility(from: dict)
        }
        
        return RolloverEligibility(
            status: .ineligible,
            hasMinimum50PercentRepayment: false,
            hasConsistentSavings: false,
            eligibilityErrors: ["Unable to check eligibility"]
        )
    }
    
    /// Create a new rollover request
    public func createRolloverRequest(
        loanId: String,
        newTenure: Int,
        guarantors: [GuarantorInfo]
    ) async throws -> LoanRollover {
        let body: [String: Any] = [
            "loan_id": loanId,
            "new_tenure": newTenure,
            "guarantors": guarantors.map { $0.toDictionary }
        ]
        
        let response = try await apiClient.post("/rollovers", body: body)
        
        if let dict = response as? [String: Any] {
            return parseRollover(from: dict)
        }
        
        throw ServerException(message: "Failed to create rollover request")
    }
    
    /// Get rollover details by ID
    public func getRolloverDetails(rolloverId: String) async throws -> LoanRollover {
        let response = try await apiClient.get("/rollovers/\(rolloverId)")
        
        if let dict = response as? [String: Any] {
            return parseRollover(from: dict)
        }
        
        throw ServerException(message: "Failed to get rollover details")
    }
    
    /// Get all rollover requests for the current member
    public func getMemberRollovers() async throws -> [LoanRollover] {
        let response = try await apiClient.get("/rollovers/my-rollovers")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseRollover(from: $0) }
        }
        
        return []
    }
    
    /// Invite a guarantor for rollover
    public func inviteGuarantor(
        rolloverId: String,
        guarantorId: String,
        guarantorName: String,
        guarantorPhone: String
    ) async throws -> RolloverGuarantor {
        let body: [String: Any] = [
            "guarantor_id": guarantorId,
            "guarantor_name": guarantorName,
            "guarantor_phone": guarantorPhone
        ]
        
        let response = try await apiClient.post("/rollovers/\(rolloverId)/guarantors", body: body)
        
        if let dict = response as? [String: Any] {
            return parseGuarantor(from: dict)
        }
        
        throw ServerException(message: "Failed to invite guarantor")
    }
    
    /// Get guarantors for a rollover
    public func getRolloverGuarantors(rolloverId: String) async throws -> [RolloverGuarantor] {
        let response = try await apiClient.get("/rollovers/\(rolloverId)/guarantors")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseGuarantor(from: $0) }
        }
        
        return []
    }
    
    /// Guarantor responds to rollover consent request
    public func guarantorRespond(
        rolloverId: String,
        guarantorId: String,
        accepted: Bool,
        reason: String?
    ) async throws -> GuarantorConsentResult {
        var body: [String: Any] = [
            "guarantor_id": guarantorId,
            "accepted": accepted
        ]
        if let reason = reason {
            body["reason"] = reason
        }
        
        let response = try await apiClient.post("/rollovers/\(rolloverId)/respond", body: body)
        
        if let dict = response as? [String: Any] {
            return GuarantorConsentResult(
                success: dict["success"] as? Bool ?? false,
                message: dict["message"] as? String ?? "",
                acceptedCount: dict["accepted_count"] as? Int ?? 0,
                declinedCount: dict["declined_count"] as? Int ?? 0,
                allConsented: dict["all_consented"] as? Bool ?? false
            )
        }
        
        throw ServerException(message: "Failed to process response")
    }
    
    /// Member cancels rollover request
    public func cancelRollover(rolloverId: String, reason: String?) async throws -> LoanRollover {
        var body: [String: Any] = [:]
        if let reason = reason {
            body["reason"] = reason
        }
        
        let response = try await apiClient.post("/rollovers/\(rolloverId)/cancel", body: body.isEmpty ? nil : body)
        
        if let dict = response as? [String: Any] {
            return parseRollover(from: dict)
        }
        
        throw ServerException(message: "Failed to cancel rollover")
    }
    
    /// Replace a guarantor who declined
    public func replaceGuarantor(
        rolloverId: String,
        oldGuarantorId: String,
        newGuarantorId: String,
        newGuarantorName: String,
        newGuarantorPhone: String
    ) async throws -> GuarantorReplaceResult {
        let body: [String: Any] = [
            "old_guarantor_id": oldGuarantorId,
            "new_guarantor_id": newGuarantorId,
            "new_guarantor_name": newGuarantorName,
            "new_guarantor_phone": newGuarantorPhone
        ]
        
        let response = try await apiClient.post("/rollovers/\(rolloverId)/replace-guarantor", body: body)
        
        if let dict = response as? [String: Any] {
            let guarantors = (dict["guarantors"] as? [[String: Any]])?.map { parseGuarantor(from: $0) } ?? []
            var newGuarantor: RolloverGuarantor? = nil
            if let guarantorDict = dict["new_guarantor"] as? [String: Any] {
                newGuarantor = parseGuarantor(from: guarantorDict)
            }
            
            return GuarantorReplaceResult(
                success: dict["success"] as? Bool ?? false,
                message: dict["message"] as? String ?? "",
                newGuarantor: newGuarantor,
                guarantors: guarantors
            )
        }
        
        throw ServerException(message: "Failed to replace guarantor")
    }
    
    // MARK: - Parsing Methods
    
    private func parseRollover(from dict: [String: Any]) -> LoanRollover {
        return LoanRollover(
            id: dict["id"] as? String ?? "",
            originalLoanId: dict["original_loan_id"] as? String ?? "",
            newLoanId: dict["new_loan_id"] as? String,
            memberId: dict["member_id"] as? String ?? "",
            memberName: dict["member_name"] as? String ?? "",
            memberPhone: dict["member_phone"] as? String ?? "",
            originalPrincipal: (dict["original_principal"] as? Double) ?? (dict["original_principal"] as? Int).map { Double($0) } ?? 0,
            outstandingBalance: (dict["outstanding_balance"] as? Double) ?? (dict["outstanding_balance"] as? Int).map { Double($0) } ?? 0,
            totalRepaid: (dict["total_repaid"] as? Double) ?? (dict["total_repaid"] as? Int).map { Double($0) } ?? 0,
            repaymentPercentage: (dict["repayment_percentage"] as? Double) ?? (dict["repayment_percentage"] as? Int).map { Double($0) } ?? 0,
            newTenure: dict["new_tenure"] as? Int ?? 6,
            newInterestRate: (dict["new_interest_rate"] as? Double) ?? (dict["new_interest_rate"] as? Int).map { Double($0) } ?? 0,
            newMonthlyRepayment: (dict["new_monthly_repayment"] as? Double) ?? (dict["new_monthly_repayment"] as? Int).map { Double($0) } ?? 0,
            newTotalRepayment: (dict["new_total_repayment"] as? Double) ?? (dict["new_total_repayment"] as? Int).map { Double($0) } ?? 0,
            status: parseRolloverStatus(dict["status"] as? String ?? "pending"),
            statusReason: dict["status_reason"] as? String,
            requestedAt: parseDate(dict["requested_at"]),
            guarantorConsentDeadline: parseOptionalDate(dict["guarantor_consent_deadline"]),
            approvedAt: parseOptionalDate(dict["approved_at"]),
            rejectedAt: parseOptionalDate(dict["rejected_at"]),
            completedAt: parseOptionalDate(dict["completed_at"]),
            cancelledAt: parseOptionalDate(dict["cancelled_at"]),
            adminNotes: dict["admin_notes"] as? String,
            rejectionReason: dict["rejection_reason"] as? String
        )
    }
    
    private func parseGuarantor(from dict: [String: Any]) -> RolloverGuarantor {
        return RolloverGuarantor(
            id: dict["id"] as? String ?? "",
            rolloverId: dict["rollover_id"] as? String ?? "",
            guarantorId: dict["guarantor_id"] as? String ?? "",
            guarantorName: dict["guarantor_name"] as? String ?? "",
            guarantorPhone: dict["guarantor_phone"] as? String ?? "",
            status: parseGuarantorStatus(dict["status"] as? String ?? "pending"),
            declineReason: dict["decline_reason"] as? String,
            invitedAt: parseOptionalDate(dict["invited_at"]),
            respondedAt: parseOptionalDate(dict["responded_at"])
        )
    }
    
    private func parseEligibility(from dict: [String: Any]) -> RolloverEligibility {
        return RolloverEligibility(
            status: parseEligibilityStatus(dict["status"] as? String ?? "unknown"),
            hasMinimum50PercentRepayment: dict["has_minimum_50_percent_repayment"] as? Bool ?? false,
            hasConsistentSavings: dict["has_consistent_savings"] as? Bool ?? false,
            eligibilityErrors: dict["eligibility_errors"] as? [String] ?? [],
            eligibilityWarnings: dict["eligibility_warnings"] as? [String] ?? [],
            repaymentPercentage: (dict["repayment_percentage"] as? Double) ?? 0,
            consecutiveSavingsMonths: dict["consecutive_savings_months"] as? Int ?? 0
        )
    }
    
    private func parseRolloverStatus(_ status: String) -> RolloverStatus {
        switch status {
        case "initial": return .initial
        case "checking_eligibility": return .checkingEligibility
        case "pending": return .pending
        case "awaiting_admin_approval": return .awaitingAdminApproval
        case "approved": return .approved
        case "rejected": return .rejected
        case "completed": return .completed
        case "cancelled": return .cancelled
        case "failed": return .failed
        default: return .pending
        }
    }
    
    private func parseGuarantorStatus(_ status: String) -> GuarantorConsentStatus {
        switch status {
        case "pending": return .pending
        case "invited": return .invited
        case "accepted": return .accepted
        case "declined": return .declined
        case "expired": return .expired
        default: return .pending
        }
    }
    
    private func parseEligibilityStatus(_ status: String) -> RolloverEligibilityStatus {
        switch status {
        case "eligible": return .eligible
        case "ineligible": return .ineligible
        case "checking": return .checking
        case "error": return .error
        default: return .unknown
        }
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

/// Helper struct for guarantor info
public struct GuarantorInfo {
    public let guarantorId: String
    public let guarantorName: String
    public let guarantorPhone: String
    
    public init(guarantorId: String, guarantorName: String, guarantorPhone: String) {
        self.guarantorId = guarantorId
        self.guarantorName = guarantorName
        self.guarantorPhone = guarantorPhone
    }
    
    public var toDictionary: [String: Any] {
        return [
            "guarantor_id": guarantorId,
            "guarantor_name": guarantorName,
            "guarantor_phone": guarantorPhone
        ]
    }
}