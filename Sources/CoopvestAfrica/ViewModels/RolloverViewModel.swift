import Foundation

/// ViewModel for managing rollover state
public class RolloverViewModel {
    public private(set) var rolloverState: RolloverState = RolloverState()
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?
    
    public var onStateChanged: ((RolloverState) -> Void)?
    public var onLoadingChanged: ((Bool) -> Void)?
    public var onError: ((String) -> Void)?
    
    private let rolloverService = RolloverService.shared
    
    public init() {}
    
    // MARK: - Rollover Operations
    
    /// Check rollover eligibility for a loan
    public func checkEligibility(loanId: String) async {
        await updateLoading(true, nil)
        
        do {
            let eligibility = try await rolloverService.checkEligibility(loanId: loanId)
            
            await updateState { state in
                state.eligibility = eligibility
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to check eligibility.")
            onError?("Failed to check eligibility.")
        }
    }
    
    /// Create a rollover request
    public func createRolloverRequest(
        loanId: String,
        newTenure: Int,
        guarantors: [GuarantorInfo]
    ) async -> LoanRollover? {
        await updateLoading(true, nil)
        
        do {
            let rollover = try await rolloverService.createRolloverRequest(
                loanId: loanId,
                newTenure: newTenure,
                guarantors: guarantors
            )
            
            await updateState { state in
                state.currentRollover = rollover
                state.status = rollover.status
                self.isLoading = false
            }
            
            return rollover
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return nil
        } catch {
            await updateLoading(false, "Failed to create rollover request.")
            onError?("Failed to create rollover request.")
            return nil
        }
    }
    
    /// Get rollover details
    public func getRolloverDetails(rolloverId: String) async {
        await updateLoading(true, nil)
        
        do {
            let rollover = try await rolloverService.getRolloverDetails(rolloverId: rolloverId)
            
            await updateState { state in
                state.currentRollover = rollover
                state.status = rollover.status
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get rollover details.")
            onError?("Failed to get rollover details.")
        }
    }
    
    /// Get all rollovers for current member
    public func getMemberRollovers() async {
        await updateLoading(true, nil)
        
        do {
            let rollovers = try await rolloverService.getMemberRollovers()
            
            await updateState { state in
                state.rolloverHistory = rollovers
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get rollovers.")
            onError?("Failed to get rollovers.")
        }
    }
    
    // MARK: - Guarantor Operations
    
    /// Invite a guarantor
    public func inviteGuarantor(
        rolloverId: String,
        guarantorId: String,
        guarantorName: String,
        guarantorPhone: String
    ) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let guarantor = try await rolloverService.inviteGuarantor(
                rolloverId: rolloverId,
                guarantorId: guarantorId,
                guarantorName: guarantorName,
                guarantorPhone: guarantorPhone
            )
            
            await updateState { state in
                state.guarantors.append(guarantor)
                self.isLoading = false
            }
            
            return true
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to invite guarantor.")
            onError?("Failed to invite guarantor.")
            return false
        }
    }
    
    /// Get rollover guarantors
    public func getGuarantors(rolloverId: String) async {
        await updateLoading(true, nil)
        
        do {
            let guarantors = try await rolloverService.getRolloverGuarantors(rolloverId: rolloverId)
            
            await updateState { state in
                state.guarantors = guarantors
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get guarantors.")
            onError?("Failed to get guarantors.")
        }
    }
    
    /// Respond to guarantor request
    public func respondAsGuarantor(
        rolloverId: String,
        guarantorId: String,
        accepted: Bool,
        reason: String?
    ) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let result = try await rolloverService.guarantorRespond(
                rolloverId: rolloverId,
                guarantorId: guarantorId,
                accepted: accepted,
                reason: reason
            )
            
            await updateLoading(false, nil)
            
            return result.success
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to respond.")
            onError?("Failed to respond.")
            return false
        }
    }
    
    /// Cancel rollover request
    public func cancelRollover(rolloverId: String, reason: String?) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            _ = try await rolloverService.cancelRollover(rolloverId: rolloverId, reason: reason)
            
            await updateState { state in
                state.status = .cancelled
                state.currentRollover = nil
                self.isLoading = false
            }
            
            return true
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to cancel rollover.")
            onError?("Failed to cancel rollover.")
            return false
        }
    }
    
    /// Replace guarantor
    public func replaceGuarantor(
        rolloverId: String,
        oldGuarantorId: String,
        newGuarantorId: String,
        newGuarantorName: String,
        newGuarantorPhone: String
    ) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let result = try await rolloverService.replaceGuarantor(
                rolloverId: rolloverId,
                oldGuarantorId: oldGuarantorId,
                newGuarantorId: newGuarantorId,
                newGuarantorName: newGuarantorName,
                newGuarantorPhone: newGuarantorPhone
            )
            
            await updateState { state in
                state.guarantors = result.guarantors
                self.isLoading = false
            }
            
            return result.success
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to replace guarantor.")
            onError?("Failed to replace guarantor.")
            return false
        }
    }
    
    /// Clear error
    public func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Methods
    
    private func updateState(_ block: (inout RolloverState) -> Void) async {
        block(&rolloverState)
        onStateChanged?(rolloverState)
    }
    
    private func updateLoading(_ loading: Bool, _ error: String?) {
        isLoading = loading
        errorMessage = error
        onLoadingChanged?(loading)
    }
}

/// Factory for creating RolloverViewModel
public class RolloverViewModelFactory {
    public static func create() -> RolloverViewModel {
        return RolloverViewModel()
    }
}