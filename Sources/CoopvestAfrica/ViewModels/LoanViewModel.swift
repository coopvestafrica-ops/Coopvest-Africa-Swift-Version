import Foundation

/// ViewModel for managing loan state
public class LoanViewModel {
    public private(set) var loansState: LoansState = LoansState()
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?
    
    public var onStateChanged: ((LoansState) -> Void)?
    public var onLoadingChanged: ((Bool) -> Void)?
    public var onError: ((String) -> Void)?
    
    private let loanService = LoanService.shared
    
    public init() {}
    
    // MARK: - Loan Operations
    
    /// Load all loans
    public func loadLoans() async {
        await updateState { state in
            state.status = .loading
            self.isLoading = true
            self.errorMessage = nil
        }
        
        do {
            let loans = try await loanService.getLoans()
            
            await updateState { state in
                state.status = .loaded
                state.loans = loans
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateState { state in
                self.errorMessage = error.message
                state.status = .error
                state.error = error.message
                self.isLoading = false
            }
            onError?(error.message)
        } catch {
            await updateState { state in
                self.errorMessage = "Failed to load loans."
                state.status = .error
                state.error = "Failed to load loans."
                self.isLoading = false
            }
            onError?("Failed to load loans.")
        }
    }
    
    /// Load a specific loan
    public func loadLoan(id: String) async {
        await updateLoading(true, nil)
        
        do {
            let loan = try await loanService.getLoan(id: id)
            
            await updateState { state in
                state.selectedLoan = loan
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to load loan details.")
            onError?("Failed to load loan details.")
        }
    }
    
    /// Apply for a new loan
    public func applyForLoan(amount: Double, tenure: Int, purpose: String?, type: String = "Personal Loan") async -> Loan? {
        await updateLoading(true, nil)
        
        do {
            let loan = try await loanService.applyForLoan(
                amount: amount,
                tenure: tenure,
                purpose: purpose,
                type: type
            )
            
            await updateState { state in
                state.loans.insert(loan, at: 0)
                self.isLoading = false
            }
            
            return loan
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return nil
        } catch {
            await updateLoading(false, "Failed to apply for loan.")
            onError?("Failed to apply for loan.")
            return nil
        }
    }
    
    /// Cancel a loan
    public func cancelLoan(id: String) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            try await loanService.cancelLoan(id: id)
            
            await updateState { state in
                state.loans.removeAll { $0.id == id }
                self.isLoading = false
            }
            
            return true
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to cancel loan.")
            onError?("Failed to cancel loan.")
            return false
        }
    }
    
    // MARK: - Guarantor Operations
    
    /// Load guarantors for a loan
    public func loadGuarantors(loanId: String) async {
        await updateLoading(true, nil)
        
        do {
            let guarantors = try await loanService.getGuarantors(loanId: loanId)
            
            await updateState { state in
                state.guarantors = guarantors
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to load guarantors.")
            onError?("Failed to load guarantors.")
        }
    }
    
    /// Verify guarantor with QR token
    public func verifyGuarantor(loanId: String, token: String) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let guarantor = try await loanService.verifyGuarantor(
                loanId: loanId,
                guarantorToken: token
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
            await updateLoading(false, "Failed to verify guarantor.")
            onError?("Failed to verify guarantor.")
            return false
        }
    }
    
    /// Get loan eligibility
    public func getLoanEligibility() async -> LoanEligibility? {
        await updateLoading(true, nil)
        
        do {
            let eligibility = try await loanService.calculateEligibility()
            
            await updateLoading(false, nil)
            
            return eligibility
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return nil
        } catch {
            await updateLoading(false, "Failed to calculate eligibility.")
            onError?("Failed to calculate eligibility.")
            return nil
        }
    }
    
    /// Check rollover eligibility
    public func checkRolloverEligibility(loanId: String) async -> RolloverEligibility? {
        await updateLoading(true, nil)
        
        do {
            let eligibility = try await loanService.checkRolloverEligibility(loanId: loanId)
            
            await updateLoading(false, nil)
            
            return eligibility
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return nil
        } catch {
            await updateLoading(false, "Failed to check rollover eligibility.")
            onError?("Failed to check rollover eligibility.")
            return nil
        }
    }
    
    /// Request rollover
    public func requestRollover(loanId: String) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            try await loanService.requestRollover(loanId: loanId)
            
            await updateLoading(false, nil)
            
            return true
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to request rollover.")
            onError?("Failed to request rollover.")
            return false
        }
    }
    
    /// Clear error
    public func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Methods
    
    private func updateState(_ block: (inout LoansState) -> Void) async {
        block(&loansState)
        onStateChanged?(loansState)
    }
    
    private func updateLoading(_ loading: Bool, _ error: String?) {
        isLoading = loading
        errorMessage = error
        onLoadingChanged?(loading)
    }
}

/// Factory for creating LoanViewModel
public class LoanViewModelFactory {
    public static func create() -> LoanViewModel {
        return LoanViewModel()
    }
}