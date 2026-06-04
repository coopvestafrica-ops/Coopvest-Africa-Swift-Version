import Foundation

/// ViewModel for managing wallet state
public class WalletViewModel {
    public private(set) var walletState: WalletState = WalletState()
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?
    
    public var onStateChanged: ((WalletState) -> Void)?
    public var onLoadingChanged: ((Bool) -> Void)?
    public var onError: ((String) -> Void)?
    
    private let walletService = WalletService.shared
    
    public init() {}
    
    // MARK: - Wallet Operations
    
    /// Load wallet
    public func loadWallet() async {
        await updateState { state in
            state.status = .loading
            self.isLoading = true
            self.errorMessage = nil
        }
        
        do {
            let wallet = try await walletService.getWallet()
            
            await updateState { state in
                state.status = .loaded
                state.wallet = wallet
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
                self.errorMessage = "Failed to load wallet."
                state.status = .error
                state.error = "Failed to load wallet."
                self.isLoading = false
            }
            onError?("Failed to load wallet.")
        }
    }
    
    /// Load transactions
    public func loadTransactions(limit: Int = 50, offset: Int = 0) async {
        await updateLoading(true, nil)
        
        do {
            let transactions = try await walletService.getTransactions(limit: limit, offset: offset)
            
            await updateState { state in
                state.transactions = transactions
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to load transactions.")
            onError?("Failed to load transactions.")
        }
    }
    
    /// Make contribution
    public func makeContribution(amount: Double, paymentMethod: String? = nil) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let transaction = try await walletService.makeContribution(
                amount: amount,
                paymentMethod: paymentMethod
            )
            
            await updateState { state in
                state.transactions.insert(transaction, at: 0)
                self.isLoading = false
            }
            
            return true
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to make contribution.")
            onError?("Failed to make contribution.")
            return false
        }
    }
    
    /// Request withdrawal
    public func requestWithdrawal(amount: Double, bankAccount: String? = nil) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let transaction = try await walletService.requestWithdrawal(
                amount: amount,
                bankAccount: bankAccount
            )
            
            await updateState { state in
                state.transactions.insert(transaction, at: 0)
                self.isLoading = false
            }
            
            return true
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to request withdrawal.")
            onError?("Failed to request withdrawal.")
            return false
        }
    }
    
    // MARK: - Savings Goals
    
    /// Load savings goals
    public func loadSavingsGoals() async {
        await updateLoading(true, nil)
        
        do {
            let goals = try await walletService.getSavingsGoals()
            
            await updateState { state in
                state.savingsGoals = goals
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to load savings goals.")
            onError?("Failed to load savings goals.")
        }
    }
    
    /// Create savings goal
    public func createSavingsGoal(
        name: String,
        targetAmount: Double,
        monthlyContribution: Double,
        targetDate: Date,
        description: String? = nil
    ) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let goal = try await walletService.createSavingsGoal(
                name: name,
                targetAmount: targetAmount,
                monthlyContribution: monthlyContribution,
                targetDate: targetDate,
                description: description
            )
            
            await updateState { state in
                state.savingsGoals.insert(goal, at: 0)
                self.isLoading = false
            }
            
            return true
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to create savings goal.")
            onError?("Failed to create savings goal.")
            return false
        }
    }
    
    /// Add to savings goal
    public func addToSavingsGoal(goalId: String, amount: Double) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let goal = try await walletService.addToSavingsGoal(
                goalId: goalId,
                amount: amount
            )
            
            await updateState { state in
                if let index = state.savingsGoals.firstIndex(where: { $0.id == goalId }) {
                    state.savingsGoals[index] = goal
                }
                self.isLoading = false
            }
            
            return true
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to add to savings goal.")
            onError?("Failed to add to savings goal.")
            return false
        }
    }
    
    /// Generate statement
    public func generateStatement(from: Date, to: Date) async -> String? {
        await updateLoading(true, nil)
        
        do {
            let url = try await walletService.generateStatement(from: from, to: to)
            
            await updateLoading(false, nil)
            
            return url
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return nil
        } catch {
            await updateLoading(false, "Failed to generate statement.")
            onError?("Failed to generate statement.")
            return nil
        }
    }
    
    /// Clear error
    public func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Methods
    
    private func updateState(_ block: (inout WalletState) -> Void) async {
        block(&walletState)
        onStateChanged?(walletState)
    }
    
    private func updateLoading(_ loading: Bool, _ error: String?) {
        isLoading = loading
        errorMessage = error
        onLoadingChanged?(loading)
    }
}

/// Factory for creating WalletViewModel
public class WalletViewModelFactory {
    public static func create() -> WalletViewModel {
        return WalletViewModel()
    }
}