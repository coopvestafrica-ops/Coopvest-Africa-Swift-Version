import Foundation

/// Dashboard State
public struct DashboardState: Equatable {
    public var summary: DashboardSummary?
    public var announcements: [Announcement]
    public var notifications: [AppNotification]
    public var pendingGuarantorRequests: [GuarantorRequest]
    public var monthlyContributions: [MonthlyContribution]
    public var documents: [Document]
    public var error: String?
    public var isLoading: Bool
    public var isRefreshing: Bool
    
    public init(
        summary: DashboardSummary? = nil,
        announcements: [Announcement] = [],
        notifications: [AppNotification] = [],
        pendingGuarantorRequests: [GuarantorRequest] = [],
        monthlyContributions: [MonthlyContribution] = [],
        documents: [Document] = [],
        error: String? = nil,
        isLoading: Bool = false,
        isRefreshing: Bool = false
    ) {
        self.summary = summary
        self.announcements = announcements
        self.notifications = notifications
        self.pendingGuarantorRequests = pendingGuarantorRequests
        self.monthlyContributions = monthlyContributions
        self.documents = documents
        self.error = error
        self.isLoading = isLoading
        self.isRefreshing = isRefreshing
    }
    
    public var totalUnreadCount: Int {
        return (summary?.unreadNotifications ?? 0) + (summary?.unreadAnnouncements ?? 0)
    }
}

/// ViewModel for managing dashboard state
public class DashboardViewModel {
    public private(set) var dashboardState: DashboardState = DashboardState()
    public private(set) var isLoading = false
    public private(set) var errorMessage: String?
    
    public var onStateChanged: ((DashboardState) -> Void)?
    public var onLoadingChanged: ((Bool) -> Void)?
    public var onError: ((String) -> Void)?
    
    private let dashboardService = DashboardService.shared
    private let walletService = WalletService.shared
    private let loanService = LoanService.shared
    
    public init() {}
    
    // MARK: - Dashboard Operations
    
    /// Load all dashboard data
    public func loadDashboard() async {
        await updateLoading(true, nil)
        
        do {
            async let summaryTask = dashboardService.getDashboardSummary()
            async let announcementsTask = dashboardService.getAnnouncements()
            async let notificationsTask = dashboardService.getNotifications()
            async let guarantorRequestsTask = dashboardService.getPendingGuarantorRequests()
            async let monthlyContributionsTask = dashboardService.getMonthlyContributions()
            async let documentsTask = dashboardService.getDocuments()
            
            let (summary, announcementsResponse, notificationsResponse, guarantorRequests, contributions, documents) = 
                try await (summaryTask, announcementsTask, notificationsTask, guarantorRequestsTask, monthlyContributionsTask, documentsTask)
            
            await updateState { state in
                state.summary = summary
                state.announcements = announcementsResponse.announcements
                state.notifications = notificationsResponse.notifications
                state.pendingGuarantorRequests = guarantorRequests
                state.monthlyContributions = contributions
                state.documents = documents
                state.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to load dashboard.")
            onError?("Failed to load dashboard.")
        }
    }
    
    /// Refresh dashboard data
    public func refreshDashboard() async {
        await updateState { state in
            state.isRefreshing = true
        }
        
        await loadDashboard()
        
        await updateState { state in
            state.isRefreshing = false
        }
    }
    
    /// Get dashboard summary only
    public func getSummary() async {
        await updateLoading(true, nil)
        
        do {
            let summary = try await dashboardService.getDashboardSummary()
            
            await updateState { state in
                state.summary = summary
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get summary.")
            onError?("Failed to get summary.")
        }
    }
    
    // MARK: - Announcement Operations
    
    /// Get announcements
    public func getAnnouncements() async {
        await updateLoading(true, nil)
        
        do {
            let response = try await dashboardService.getAnnouncements()
            
            await updateState { state in
                state.announcements = response.announcements
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get announcements.")
            onError?("Failed to get announcements.")
        }
    }
    
    /// Mark announcement as read
    public func markAnnouncementAsRead(announcementId: String) async -> Bool {
        do {
            let success = try await dashboardService.markAnnouncementAsRead(announcementId: announcementId)
            
            if success {
                await updateState { state in
                    if let index = state.announcements.firstIndex(where: { $0.id == announcementId }) {
                        state.announcements[index].isRead = true
                    }
                }
            }
            
            return success
        } catch {
            return false
        }
    }
    
    // MARK: - Notification Operations
    
    /// Get notifications
    public func getNotifications() async {
        await updateLoading(true, nil)
        
        do {
            let response = try await dashboardService.getNotifications()
            
            await updateState { state in
                state.notifications = response.notifications
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get notifications.")
            onError?("Failed to get notifications.")
        }
    }
    
    /// Mark notification as read
    public func markNotificationAsRead(notificationId: String) async -> Bool {
        do {
            let success = try await dashboardService.markNotificationAsRead(notificationId: notificationId)
            
            if success {
                await updateState { state in
                    if let index = state.notifications.firstIndex(where: { $0.id == notificationId }) {
                        state.notifications[index].isRead = true
                    }
                }
            }
            
            return success
        } catch {
            return false
        }
    }
    
    /// Mark all notifications as read
    public func markAllNotificationsAsRead() async -> Bool {
        do {
            let success = try await dashboardService.markAllNotificationsAsRead()
            
            if success {
                await updateState { state in
                    for i in 0..<state.notifications.count {
                        state.notifications[i].isRead = true
                    }
                }
            }
            
            return success
        } catch {
            return false
        }
    }
    
    /// Delete notification
    public func deleteNotification(notificationId: String) async -> Bool {
        do {
            let success = try await dashboardService.deleteNotification(notificationId: notificationId)
            
            if success {
                await updateState { state in
                    state.notifications.removeAll { $0.id == notificationId }
                }
            }
            
            return success
        } catch {
            return false
        }
    }
    
    // MARK: - Guarantor Request Operations
    
    /// Get pending guarantor requests
    public func getPendingGuarantorRequests() async {
        await updateLoading(true, nil)
        
        do {
            let requests = try await dashboardService.getPendingGuarantorRequests()
            
            await updateState { state in
                state.pendingGuarantorRequests = requests
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get guarantor requests.")
            onError?("Failed to get guarantor requests.")
        }
    }
    
    /// Accept guarantor request
    public func acceptGuarantorRequest(requestId: String) async -> Bool {
        do {
            let success = try await dashboardService.acceptGuarantorRequest(requestId: requestId)
            
            if success {
                await updateState { state in
                    state.pendingGuarantorRequests.removeAll { $0.id == requestId }
                }
            }
            
            return success
        } catch {
            return false
        }
    }
    
    /// Decline guarantor request
    public func declineGuarantorRequest(requestId: String, reason: String?) async -> Bool {
        do {
            let success = try await dashboardService.declineGuarantorRequest(requestId: requestId, reason: reason)
            
            if success {
                await updateState { state in
                    state.pendingGuarantorRequests.removeAll { $0.id == requestId }
                }
            }
            
            return success
        } catch {
            return false
        }
    }
    
    // MARK: - Document Operations
    
    /// Get documents
    public func getDocuments() async {
        await updateLoading(true, nil)
        
        do {
            let documents = try await dashboardService.getDocuments()
            
            await updateState { state in
                state.documents = documents
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get documents.")
            onError?("Failed to get documents.")
        }
    }
    
    /// Upload document
    public func uploadDocument(type: DocumentType, fileData: Data, fileName: String) async -> Bool {
        await updateLoading(true, nil)
        
        do {
            let document = try await dashboardService.uploadDocument(
                type: type.rawValue,
                fileData: fileData,
                fileName: fileName
            )
            
            await updateState { state in
                state.documents.append(document)
                self.isLoading = false
            }
            
            return true
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
            return false
        } catch {
            await updateLoading(false, "Failed to upload document.")
            onError?("Failed to upload document.")
            return false
        }
    }
    
    /// Delete document
    public func deleteDocument(documentId: String) async -> Bool {
        do {
            let success = try await dashboardService.deleteDocument(documentId: documentId)
            
            if success {
                await updateState { state in
                    state.documents.removeAll { $0.id == documentId }
                }
            }
            
            return success
        } catch {
            return false
        }
    }
    
    // MARK: - Monthly Contributions
    
    /// Get monthly contributions
    public func getMonthlyContributions(year: Int? = nil) async {
        await updateLoading(true, nil)
        
        do {
            let contributions = try await dashboardService.getMonthlyContributions(year: year)
            
            await updateState { state in
                state.monthlyContributions = contributions
                self.isLoading = false
            }
        } catch let error as ApiException {
            await updateLoading(false, error.message)
            onError?(error.message)
        } catch {
            await updateLoading(false, "Failed to get contributions.")
            onError?("Failed to get contributions.")
        }
    }
    
    // MARK: - Quick Actions
    
    /// Load wallet summary for dashboard
    public func loadWalletSummary() async {
        do {
            let wallet = try await walletService.getWallet()
            let transactions = try await walletService.getTransactions(limit: 5)
            
            await updateState { state in
                // Summary is already available via dashboardService
            }
        } catch {
            // Ignore errors for partial load
        }
    }
    
    /// Load loans summary for dashboard
    public func loadLoansSummary() async {
        do {
            let loans = try await loanService.getLoans()
            
            await updateState { state in
                // Update summary with loan count
                if var summary = state.summary {
                    let activeLoans = loans.filter { $0.status == "active" || $0.status == "repaying" }.count
                    // Note: In a real implementation, you'd update summary here
                }
            }
        } catch {
            // Ignore errors for partial load
        }
    }
    
    // MARK: - Private Methods
    
    private func updateState(_ block: (inout DashboardState) -> Void) async {
        block(&dashboardState)
        onStateChanged?(dashboardState)
    }
    
    private func updateLoading(_ loading: Bool, _ error: String?) {
        isLoading = loading
        errorMessage = error
        onLoadingChanged?(loading)
    }
    
    /// Clear error
    public func clearError() {
        errorMessage = nil
    }
}

/// Factory for creating DashboardViewModel
public class DashboardViewModelFactory {
    public static func create() -> DashboardViewModel {
        return DashboardViewModel()
    }
}