import Foundation

/// Referral Service
public class ReferralService {
    private let apiClient: ApiClient
    
    public static let shared = ReferralService()
    
    private init() {
        self.apiClient = ApiClient.shared
    }
    
    // MARK: - Referral Operations
    
    /// Get user's referral summary
    public func getReferralSummary() async throws -> ReferralSummary {
        let response = try await apiClient.get("/referrals/summary")
        
        if let dict = response as? [String: Any] {
            return parseReferralSummary(from: dict)
        }
        
        // Return mock data for demo
        return getMockReferralSummary()
    }
    
    /// Get user's referral code
    public func getReferralCode() async throws -> String {
        let response = try await apiClient.get("/referrals/my-code")
        
        if let dict = response as? [String: Any],
           let code = dict["referral_code"] as? String {
            return code
        }
        
        // Generate mock code
        return "COOP\(UUID().uuidString.prefix(6).uppercased())"
    }
    
    /// Get all user's referrals
    public func getMyReferrals() async throws -> [Referral] {
        let response = try await apiClient.get("/referrals/my-referrals")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseReferral(from: $0) }
        }
        
        return []
    }
    
    /// Register a new referral
    public func registerReferral(
        referralCode: String,
        referredUserId: String,
        referredUserName: String
    ) async throws -> Referral {
        let body: [String: Any] = [
            "referral_code": referralCode,
            "referred_user_id": referredUserId,
            "referred_user_name": referredUserName
        ]
        
        let response = try await apiClient.post("/referrals/register", body: body)
        
        if let dict = response as? [String: Any] {
            return parseReferral(from: dict)
        }
        
        throw ServerException(message: "Failed to register referral")
    }
    
    /// Check referral status
    public func checkReferralStatus(referralId: String) async throws -> [String: Any] {
        let response = try await apiClient.get("/referrals/\(referralId)/status")
        
        if let dict = response as? [String: Any] {
            return dict
        }
        
        throw ServerException(message: "Failed to check referral status")
    }
    
    /// Confirm a referral
    public func confirmReferral(referralId: String, userId: String) async throws -> Referral {
        let body: [String: Any] = ["user_id": userId]
        let response = try await apiClient.post("/referrals/\(referralId)/confirm", body: body)
        
        if let dict = response as? [String: Any] {
            return parseReferral(from: dict)
        }
        
        throw ServerException(message: "Failed to confirm referral")
    }
    
    /// Apply referral bonus to a loan
    public func applyBonusToLoan(request: ApplyBonusRequest) async throws -> ApplyBonusResponse {
        let body: [String: Any] = [
            "loan_id": request.loanId,
            "loan_type": request.loanType,
            "loan_amount": request.loanAmount,
            "tenure_months": request.tenureMonths
        ]
        
        let response = try await apiClient.post("/referrals/apply-bonus", body: body)
        
        if let dict = response as? [String: Any] {
            return ApplyBonusResponse(
                success: dict["success"] as? Bool ?? false,
                message: dict["message"] as? String,
                bonusAmount: dict["bonus_amount"] as? Double,
                newInterestRate: dict["new_interest_rate"] as? Double,
                newMonthlyRepayment: dict["new_monthly_repayment"] as? Double,
                loanId: request.loanId
            )
        }
        
        throw ServerException(message: "Failed to apply bonus")
    }
    
    /// Calculate loan interest with referral bonus
    public func calculateInterestWithBonus(request: InterestCalculationRequest) async throws -> LoanInterestCalculation {
        let body: [String: Any] = [
            "loan_type": request.loanType,
            "loan_amount": request.loanAmount,
            "tenure_months": request.tenureMonths
        ]
        
        let response = try await apiClient.post("/referrals/calculate-interest", body: body)
        
        if let dict = response as? [String: Any] {
            return parseInterestCalculation(from: dict)
        }
        
        // Calculate locally as fallback
        let summary = try await getReferralSummary()
        return LoanInterestCalculation.calculate(
            loanType: request.loanType,
            baseInterestRate: getBaseInterestRate(request.loanType),
            referralBonusPercent: summary.isBonusAvailable ? summary.currentTierBonus : 0,
            loanAmount: request.loanAmount,
            tenureMonths: request.tenureMonths,
            bonusAvailable: summary.isBonusAvailable
        )
    }
    
    /// Get share link for referral
    public func getShareLink() async throws -> ShareLinkResponse {
        let response = try await apiClient.get("/referrals/share-link")
        
        if let dict = response as? [String: Any] {
            return ShareLinkResponse(
                success: dict["success"] as? Bool ?? true,
                shareLink: dict["share_link"] as? String ?? "",
                referralCode: dict["referral_code"] as? String ?? ""
            )
        }
        
        // Generate share link
        let code = try await getReferralCode()
        return ShareLinkResponse(
            success: true,
            shareLink: "https://coopvest.app/register?ref=\(code)",
            referralCode: code
        )
    }
    
    // MARK: - Private Methods
    
    private func getBaseInterestRate(_ loanType: String) -> Double {
        switch loanType {
        case "Quick Loan": return 5.0
        case "Flexi Loan": return 6.0
        case "Emergency Loan": return 7.0
        case "Business Loan": return 8.0
        default: return 5.0
        }
    }
    
    private func parseReferral(from dict: [String: Any]) -> Referral {
        return Referral(
            id: dict["id"] as? String ?? "",
            referrerId: dict["referrer_id"] as? String ?? "",
            referrerName: dict["referrer_name"] as? String ?? "",
            referredId: dict["referred_id"] as? String ?? "",
            referredName: dict["referred_name"] as? String ?? "",
            referralCode: dict["referral_code"] as? String ?? "",
            confirmed: dict["confirmed"] as? Bool ?? false,
            isFlagged: dict["is_flagged"] as? Bool ?? false,
            flaggedReason: dict["flagged_reason"] as? String,
            confirmationDate: parseOptionalDate(dict["confirmation_date"]),
            lockInEndDate: parseOptionalDate(dict["lock_in_end_date"]),
            tierBonusPercent: (dict["tier_bonus_percent"] as? Double) ?? 0,
            bonusConsumed: dict["bonus_consumed"] as? Bool ?? false,
            bonusUsedLoanId: dict["bonus_used_loan_id"] as? String,
            kycVerified: dict["kyc_verified"] as? Bool ?? false,
            savingsCriteriaMet: dict["savings_criteria_met"] as? Bool ?? false,
            consecutiveSavingsMonths: dict["consecutive_savings_months"] as? Int ?? 0,
            totalSavingsAmount: (dict["total_savings_amount"] as? Double) ?? 0,
            minimumSavingsDate: parseOptionalDate(dict["minimum_savings_date"])
        )
    }
    
    private func parseReferralSummary(from dict: [String: Any]) -> ReferralSummary {
        let referralsArray = dict["recent_referrals"] as? [[String: Any]] ?? []
        let referrals = referralsArray.map { parseReferral(from: $0) }
        
        return ReferralSummary(
            userId: dict["user_id"] as? String ?? "",
            referralCode: dict["referral_code"] as? String ?? "",
            pendingReferrals: dict["pending_referrals"] as? Int ?? 0,
            confirmedReferrals: dict["confirmed_referrals"] as? Int ?? 0,
            totalReferrals: dict["total_referrals"] as? Int ?? 0,
            currentTierBonus: (dict["current_tier_bonus"] as? Double) ?? 0,
            currentTierDescription: dict["current_tier_description"] as? String ?? "",
            isBonusAvailable: dict["is_bonus_available"] as? Bool ?? false,
            nextBonusUnlockDate: parseOptionalDate(dict["next_bonus_unlock_date"]),
            recentReferrals: referrals
        )
    }
    
    private func parseInterestCalculation(from dict: [String: Any]) -> LoanInterestCalculation {
        return LoanInterestCalculation(
            loanType: dict["loan_type"] as? String ?? "",
            baseInterestRate: (dict["base_interest_rate"] as? Double) ?? 0,
            referralBonusPercent: (dict["referral_bonus_percent"] as? Double) ?? 0,
            effectiveInterestRate: (dict["effective_interest_rate"] as? Double) ?? 0,
            loanAmount: (dict["loan_amount"] as? Double) ?? 0,
            tenureMonths: dict["tenure_months"] as? Int ?? 0,
            monthlyRepaymentBeforeBonus: (dict["monthly_repayment_before_bonus"] as? Double) ?? 0,
            monthlyRepaymentAfterBonus: (dict["monthly_repayment_after_bonus"] as? Double) ?? 0,
            totalSavingsFromBonus: (dict["total_savings_from_bonus"] as? Double) ?? 0,
            minimumInterestFloor: (dict["minimum_interest_floor"] as? Double) ?? 5,
            bonusApplied: dict["bonus_applied"] as? Bool ?? true,
            bonusNotAppliedReason: dict["bonus_not_applied_reason"] as? String
        )
    }
    
    private func parseOptionalDate(_ value: Any?) -> Date? {
        if let string = value as? String {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            return formatter.date(from: string)
        }
        return nil
    }
    
    // MARK: - Mock Data
    
    private func getMockReferralSummary() -> ReferralSummary {
        return ReferralSummary(
            userId: "user-001",
            referralCode: "COOPUSER1",
            pendingReferrals: 3,
            confirmedReferrals: 4,
            totalReferrals: 7,
            currentTierBonus: 3.0,
            currentTierDescription: "Silver Tier (3% OFF)",
            isBonusAvailable: true
        )
    }
}