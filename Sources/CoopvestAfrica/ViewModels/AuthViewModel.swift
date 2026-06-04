import Foundation

/// ObservableObject for managing authentication state
public class AuthViewModel {
    public private(set) var state: AuthState = AuthState()
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?
    
    public var onStateChanged: ((AuthState) -> Void)?
    public var onLoadingChanged: ((Bool) -> Void)?
    public var onError: ((String) -> Void)?
    
    private let authService = AuthService.shared
    
    public init() {}
    
    // MARK: - Public Methods
    
    /// Login with email and password
    public func login(email: String, password: String) async {
        await updateState { state in
            state.status = .loading
            self.isLoading = true
            self.errorMessage = nil
        }
        
        do {
            let response = try await authService.login(email: email, password: password)
            
            await updateState { state in
                state.status = .authenticated
                state.user = response.user
                state.accessToken = response.accessToken
                state.refreshToken = response.refreshToken
                self.isLoading = false
            }
        } catch let error as AuthException {
            await updateState { state in
                self.errorMessage = error.message
                state.status = .error
                self.isLoading = false
            }
            onError?(error.message)
        } catch {
            await updateState { state in
                self.errorMessage = "Login failed. Please try again."
                state.status = .error
                self.isLoading = false
            }
            onError?("Login failed. Please try again.")
        }
    }
    
    /// Register new user
    public func register(email: String, password: String, name: String, phone: String? = nil) async {
        await updateState { state in
            state.status = .loading
            self.isLoading = true
            self.errorMessage = nil
        }
        
        do {
            let response = try await authService.register(
                email: email,
                password: password,
                name: name,
                phone: phone
            )
            
            await updateState { state in
                state.status = .authenticated
                state.user = response.user
                state.accessToken = response.accessToken
                state.refreshToken = response.refreshToken
                self.isLoading = false
            }
        } catch let error as AuthException {
            await updateState { state in
                self.errorMessage = error.message
                state.status = .error
                self.isLoading = false
            }
            onError?(error.message)
        } catch {
            await updateState { state in
                self.errorMessage = "Registration failed. Please try again."
                state.status = .error
                self.isLoading = false
            }
            onError?("Registration failed. Please try again.")
        }
    }
    
    /// Logout user
    public func logout() async {
        await updateState { _ in
            self.isLoading = true
        }
        
        do {
            try await authService.logout()
        } catch {
            // Ignore logout errors
        }
        
        await updateState { state in
            state.status = .unauthenticated
            self.isLoading = false
        }
    }
    
    /// Restore session from stored tokens
    public func restoreSession() async {
        let success = await authService.restoreSession()
        
        await updateState { state in
            state.status = success ? .authenticated : .unauthenticated
        }
    }
    
    /// Request password reset
    public func requestPasswordReset(email: String) async -> Bool {
        await updateState { _ in
            self.isLoading = true
            self.errorMessage = nil
        }
        
        do {
            try await authService.requestPasswordReset(email: email)
            await updateState { _ in
                self.isLoading = false
            }
            return true
        } catch let error as ApiException {
            await updateState { _ in
                self.errorMessage = error.message
                self.isLoading = false
            }
            return false
        } catch {
            await updateState { _ in
                self.errorMessage = "Failed to request password reset."
                self.isLoading = false
            }
            return false
        }
    }
    
    /// Clear error message
    public func clearError() {
        errorMessage = nil
        if state.status == .error {
            updateStateSync { state in
                state.status = .unauthenticated
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func updateState(_ block: (inout AuthState) -> Void) async {
        block(&state)
        onStateChanged?(state)
    }
    
    private func updateStateSync(_ block: (inout AuthState) -> Void) {
        block(&state)
        onStateChanged?(state)
    }
}

/// Factory for creating AuthViewModel
public class AuthViewModelFactory {
    public static func create() -> AuthViewModel {
        return AuthViewModel()
    }
}