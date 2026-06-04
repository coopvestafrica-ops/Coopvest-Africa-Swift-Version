import Foundation

/// ViewModel for managing termination state
public class TerminationViewModel {
    public private(set) var terminationState: TerminationState = TerminationState()
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?
    
    public var onStateChanged: ((TerminationState) -> Void)?
    public var onLoadingChanged: ((Bool) -> Void)?
    public var onError: ((String) -> Void)?
    
    private let terminationService = TerminationService.shared
    
    public init() {}
    
    // MARK: - Termination Operations
    
    /// Check eligibility for termination
    public func checkEligibility() async {
        await updateLoading(true, nil)
        
        do {
            let eligibility = try await terminationService.checkEligibility()
            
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
    
    /// Submit termination request
    public func submitTerminationRequest(formData: TerminationFormData) async -> TerminationRequest? {
        await updateState { state in
            state.isSubmitting = true
            state.formData = formData
        }
        
        do {
            let request = try await terminationService.submitTerminationRequest(formData: formData)
            
            await updateState { state in
                state.currentRequest = request
                state.isSubmitting = false
            }
            
            return request
        } catch let error as ApiException {
            await updateState { state in
                state.isSubmitting = false
                self.errorMessage = error.message
            }
            onError?(error.message)
            return nil
        } catch {
            await updateState { state in
                state.isSubmitting = false
                self.errorMessage = "Failed to submit termination request."
            }
            onError?("Failed to submit termination request.")
            return nil
        }
    }
    
    /// Get current termination request
    public func getCurrentRequest() async {
        await updateLoading(true, nil)
        
        do {
            let request = try await terminationService.getCurrentRequest()
            
            await updateState { state in
                state.currentRequest = request
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get current request.")
            onError?("Failed to get current request.")
        }
    }
    
    /// Get termination request history
    public func getRequestHistory() async {
        await updateLoading(true, nil)
        
        do {
            let requests = try await terminationService.getRequestHistory()
            
            await updateState { state in
                state.requestHistory = requests
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get request history.")
            onError?("Failed to get request history.")
        }
    }
    
    /// Cancel pending termination request
    public func cancelRequest(requestId: String) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let success = try await terminationService.cancelRequest(requestId: requestId)
            
            if success {
                await updateState { state in
                    state.currentRequest = nil
                    self.isLoading = false
                }
            } else {
                await updateLoading(false, "Failed to cancel request.")
            }
            
            return success
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to cancel request.")
            onError?("Failed to cancel request.")
            return false
        }
    }
    
    /// Confirm termination
    public func confirmTermination(requestId: String) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let success = try await terminationService.confirmTermination(requestId: requestId)
            
            await updateLoading(false, nil)
            
            return success
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to confirm termination.")
            onError?("Failed to confirm termination.")
            return false
        }
    }
    
    /// Clear error
    public func clearError() {
        errorMessage = nil
    }
    
    /// Update form data
    public func updateFormData(_ formData: TerminationFormData) {
        updateState { state in
            state.formData = formData
        }
    }
    
    // MARK: - Private Methods
    
    private func updateState(_ block: (inout TerminationState) -> Void) {
        block(&terminationState)
        onStateChanged?(terminationState)
    }
    
    private func updateLoading(_ loading: Bool, _ error: String?) {
        isLoading = loading
        errorMessage = error
        onLoadingChanged?(loading)
    }
}

/// Factory for creating TerminationViewModel
public class TerminationViewModelFactory {
    public static func create() -> TerminationViewModel {
        return TerminationViewModel()
    }
}