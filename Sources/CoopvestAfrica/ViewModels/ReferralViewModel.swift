import Foundation

/// Referral State
public struct ReferralState: Equatable {
    public var summary: ReferralSummary?
    public var referrals: [Referral]
    public var myReferralCode: String?
    public var error: String?
    public var isLoading: Bool
    
    public init(
        summary: ReferralSummary? = nil,
        referrals: [Referral] = [],
        myReferralCode: String? = nil,
        error: String? = nil,
        isLoading: Bool = false
    ) {
        self.summary = summary
        self.referrals = referrals
        self.myReferralCode = myReferralCode
        self.error = error
        self.isLoading = isLoading
    }
}

/// ViewModel for managing referral state
public class ReferralViewModel {
    public private(set) var referralState: ReferralState = ReferralState()
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?
    
    public var onStateChanged: ((ReferralState) -> Void)?
    public var onLoadingChanged: ((Bool) -> Void)?
    public var onError: ((String) -> Void)?
    
    private let referralService = ReferralService.shared
    
    public init() {}
    
    // MARK: - Referral Operations
    
    /// Get referral summary
    public func getReferralSummary() async {
        await updateLoading(true, nil)
        
        do {
            let summary = try await referralService.getReferralSummary()
            
            await updateState { state in
                state.summary = summary
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get referral summary.")
            onError?("Failed to get referral summary.")
        }
    }
    
    /// Get my referral code
    public func getMyReferralCode() async {
        await updateLoading(true, nil)
        
        do {
            let code = try await referralService.getReferralCode()
            
            await updateState { state in
                state.myReferralCode = code
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get referral code.")
            onError?("Failed to get referral code.")
        }
    }
    
    /// Get my referrals
    public func getMyReferrals() async {
        await updateLoading(true, nil)
        
        do {
            let referrals = try await referralService.getMyReferrals()
            
            await updateState { state in
                state.referrals = referrals
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get referrals.")
            onError?("Failed to get referrals.")
        }
    }
    
    /// Register a referral
    public func registerReferral(
        referralCode: String,
        referredUserId: String,
        referredUserName: String
    ) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let referral = try await referralService.registerReferral(
                referralCode: referralCode,
                referredUserId: referredUserId,
                referredUserName: referredUserName
            )
            
            await updateState { state in
                state.referrals.insert(referral, at: 0)
                self.isLoading = false
            }
            
            return true
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to register referral.")
            onError?("Failed to register referral.")
            return false
        }
    }
    
    /// Apply bonus to loan
    public func applyBonusToLoan(loanId: String, loanType: String, loanAmount: Double, tenureMonths: Int) async -> ApplyBonusResponse? {
        await updateLoading(true, nil)
        
        do {
            let request = ApplyBonusRequest(
                loanId: loanId,
                loanType: loanType,
                loanAmount: loanAmount,
                tenureMonths: tenureMonths
            )
            let response = try await referralService.applyBonusToLoan(request: request)
            
            await updateLoading(false, nil)
            
            return response
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return nil
        } catch {
            await updateLoading(false, "Failed to apply bonus.")
            onError?("Failed to apply bonus.")
            return nil
        }
    }
    
    /// Calculate interest with bonus
    public func calculateInterestWithBonus(loanType: String, loanAmount: Double, tenureMonths: Int) async -> LoanInterestCalculation? {
        await updateLoading(true, nil)
        
        do {
            let request = InterestCalculationRequest(
                loanType: loanType,
                loanAmount: loanAmount,
                tenureMonths: tenureMonths
            )
            let calculation = try await referralService.calculateInterestWithBonus(request: request)
            
            await updateLoading(false, nil)
            
            return calculation
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return nil
        } catch {
            await updateLoading(false, "Failed to calculate interest.")
            onError?("Failed to calculate interest.")
            return nil
        }
    }
    
    /// Get share link
    public func getShareLink() async -> ShareLinkResponse? {
        await updateLoading(true, nil)
        
        do {
            let response = try await referralService.getShareLink()
            
            await updateLoading(false, nil)
            
            return response
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return nil
        } catch {
            await updateLoading(false, "Failed to get share link.")
            onError?("Failed to get share link.")
            return nil
        }
    }
    
    /// Clear error
    public func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Methods
    
    private func updateState(_ block: (inout ReferralState) -> Void) async {
        block(&referralState)
        onStateChanged?(referralState)
    }
    
    private func updateLoading(_ loading: Bool, _ error: String?) {
        isLoading = loading
        errorMessage = error
        onLoadingChanged?(loading)
    }
}

/// Factory for creating ReferralViewModel
public class ReferralViewModelFactory {
    public static func create() -> ReferralViewModel {
        return ReferralViewModel()
    }
}