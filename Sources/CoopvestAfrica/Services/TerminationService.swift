import Foundation

/// Termination Service
public class TerminationService {
    private let apiClient: ApiClient
    
    public static let shared = TerminationService()
    
    private init() {
        self.apiClient = ApiClient.shared
    }
    
    // MARK: - Termination Operations
    
    /// Check if user is eligible for termination
    public func checkEligibility() async throws -> TerminationEligibility {
        let response = try await apiClient.get("/termination/eligibility")
        
        if let dict = response as? [String: Any] {
            return parseEligibility(from: dict)
        }
        
        return TerminationEligibility()
    }
    
    /// Submit a termination request
    public func submitTerminationRequest(formData: TerminationFormData) async throws -> TerminationRequest {
        let body: [String: Any] = formData.toDictionary
        
        let response = try await apiClient.post("/termination/submit", body: body)
        
        if let dict = response as? [String: Any] {
            return parseTerminationRequest(from: dict)
        }
        
        throw ServerException(message: "Failed to submit termination request")
    }
    
    /// Get current termination request status
    public func getCurrentRequest() async throws -> TerminationRequest? {
        let response = try await apiClient.get("/termination/current")
        
        if let dict = response as? [String: Any] {
            return parseTerminationRequest(from: dict)
        }
        
        return nil
    }
    
    /// Get termination request history
    public func getRequestHistory() async throws -> [TerminationRequest] {
        let response = try await apiClient.get("/termination/history")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseTerminationRequest(from: $0) }
        }
        
        return []
    }
    
    /// Cancel a pending termination request
    public func cancelRequest(requestId: String) async throws -> Bool {
        let response = try await apiClient.post("/termination/\(requestId)/cancel", body: nil)
        
        if let dict = response as? [String: Any] {
            return dict["success"] as? Bool ?? false
        }
        
        return false
    }
    
    /// Confirm termination after admin approval
    public func confirmTermination(requestId: String) async throws -> Bool {
        let response = try await apiClient.post("/termination/\(requestId)/confirm", body: nil)
        
        if let dict = response as? [String: Any] {
            return dict["success"] as? Bool ?? false
        }
        
        return false
    }
    
    // MARK: - Parsing Methods
    
    private func parseEligibility(from dict: [String: Any]) -> TerminationEligibility {
        return TerminationEligibility.create(
            status: parseEligibilityStatus(dict["status"] as? String ?? "unknown"),
            hasOutstandingLoanBalance: dict["has_outstanding_loan_balance"] as? Bool ?? false,
            hasActiveRepaymentObligations: dict["has_active_repayment_obligations"] as? Bool ?? false,
            hasActiveInvestments: dict["has_active_investments"] as? Bool ?? false,
            hasLockedSavings: dict["has_locked_savings"] as? Bool ?? false,
            isGuarantorForActiveLoan: dict["is_guarantor_for_active_loan"] as? Bool ?? false,
            eligibilityErrors: dict["eligibility_errors"] as? [String] ?? [],
            eligibilityWarnings: dict["eligibility_warnings"] as? [String] ?? []
        )
    }
    
    private func parseTerminationRequest(from dict: [String: Any]) -> TerminationRequest {
        return TerminationRequest(
            id: dict["id"] as? String ?? "",
            userId: dict["user_id"] as? String ?? "",
            reason: parseTerminationReason(dict["reason"] as? String ?? "other"),
            reasonDetails: dict["reason_details"] as? String,
            exitType: parseExitType(dict["exit_type"] as? String ?? "permanent"),
            hasActiveLoan: dict["has_active_loan"] as? Bool ?? false,
            hasPendingRepayments: dict["has_pending_repayments"] as? Bool ?? false,
            hasActiveInvestments: dict["has_active_investments"] as? Bool ?? false,
            hasLockedSavings: dict["has_locked_savings"] as? Bool ?? false,
            isGuarantorForActiveLoan: dict["is_guarantor_for_active_loan"] as? Bool ?? false,
            status: dict["status"] as? String ?? "pending",
            adminNotes: dict["admin_notes"] as? String,
            rejectionReason: dict["rejection_reason"] as? String,
            requestedAt: parseDate(dict["requested_at"]),
            reviewedAt: parseOptionalDate(dict["reviewed_at"]),
            effectiveDate: parseOptionalDate(dict["effective_date"])
        )
    }
    
    private func parseTerminationReason(_ reason: String) -> TerminationReason {
        switch reason {
        case "financial_difficulties": return .financialDifficulties
        case "no_longer_needs_services": return .noLongerNeedsServices
        case "relocating": return .relocating
        case "found_alternative": return .foundAlternative
        case "dissatisfied": return .dissatisfied
        case "personal_reasons": return .personalReasons
        case "health_issues": return .healthIssues
        case "employment_change": return .employmentChange
        default: return .other
        }
    }
    
    private func parseExitType(_ exitType: String) -> TerminationExitType {
        switch exitType {
        case "permanent": return .permanent
        case "temporary": return .temporary
        default: return .permanent
        }
    }
    
    private func parseEligibilityStatus(_ status: String) -> TerminationEligibilityStatus {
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

// MARK: - TerminationFormData Extension

extension TerminationFormData {
    public var toDictionary: [String: Any] {
        return [
            "reason": reason.rawValue,
            "reason_details": reasonDetails ?? "",
            "exit_type": exitType.rawValue,
            "acknowledged_financial_obligations": acknowledgedFinancialObligations,
            "acknowledged_service_termination": acknowledgedServiceTermination,
            "acknowledged_guarantor_obligations": acknowledgedGuarantorObligations
        ]
    }
}