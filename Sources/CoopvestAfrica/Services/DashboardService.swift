import Foundation

/// Dashboard Service
public class DashboardService {
    private let apiClient: ApiClient
    
    public static let shared = DashboardService()
    
    private init() {
        self.apiClient = ApiClient.shared
    }
    
    // MARK: - Dashboard Summary
    
    /// Get dashboard summary for the current user
    public func getDashboardSummary() async throws -> DashboardSummary {
        let response = try await apiClient.get("/dashboard/summary")
        
        if let dict = response as? [String: Any] {
            return parseDashboardSummary(from: dict)
        }
        
        return DashboardSummary()
    }
    
    // MARK: - Announcements
    
    /// Get all announcements
    public func getAnnouncements(limit: Int = 20) async throws -> AnnouncementsResponse {
        let params: [String: Any] = ["limit": limit]
        let response = try await apiClient.get("/announcements", queryParameters: params)
        
        if let dict = response as? [String: Any] {
            return parseAnnouncementsResponse(from: dict)
        }
        
        return AnnouncementsResponse()
    }
    
    /// Mark announcement as read
    public func markAnnouncementAsRead(announcementId: String) async throws -> Bool {
        let response = try await apiClient.post("/announcements/\(announcementId)/read", body: nil)
        
        if let dict = response as? [String: Any] {
            return dict["success"] as? Bool ?? false
        }
        
        return false
    }
    
    /// Get single announcement
    public func getAnnouncement(id: String) async throws -> Announcement {
        let response = try await apiClient.get("/announcements/\(id)")
        
        if let dict = response as? [String: Any] {
            return parseAnnouncement(from: dict)
        }
        
        throw ServerException(message: "Failed to get announcement")
    }
    
    // MARK: - Notifications
    
    /// Get all notifications
    public func getNotifications(limit: Int = 50, offset: Int = 0) async throws -> NotificationsResponse {
        let params: [String: Any] = ["limit": limit, "offset": offset]
        let response = try await apiClient.get("/notifications", queryParameters: params)
        
        if let dict = response as? [String: Any] {
            return parseNotificationsResponse(from: dict)
        }
        
        return NotificationsResponse()
    }
    
    /// Mark notification as read
    public func markNotificationAsRead(notificationId: String) async throws -> Bool {
        let response = try await apiClient.post("/notifications/\(notificationId)/read", body: nil)
        
        if let dict = response as? [String: Any] {
            return dict["success"] as? Bool ?? false
        }
        
        return false
    }
    
    /// Mark all notifications as read
    public func markAllNotificationsAsRead() async throws -> Bool {
        let response = try await apiClient.post("/notifications/read-all", body: nil)
        
        if let dict = response as? [String: Any] {
            return dict["success"] as? Bool ?? false
        }
        
        return false
    }
    
    /// Delete notification
    public func deleteNotification(notificationId: String) async throws -> Bool {
        let response = try await apiClient.delete("/notifications/\(notificationId)")
        
        if let dict = response as? [String: Any] {
            return dict["success"] as? Bool ?? false
        }
        
        return false
    }
    
    // MARK: - Documents
    
    /// Get user's documents
    public func getDocuments() async throws -> [Document] {
        let response = try await apiClient.get("/documents")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseDocument(from: $0) }
        }
        
        return []
    }
    
    /// Upload document
    public func uploadDocument(type: String, fileData: Data, fileName: String) async throws -> Document {
        // In production, this would upload to storage
        // For now, return mock document
        return Document(
            id: UUID().uuidString,
            userId: "",
            type: parseDocumentType(type),
            name: fileName,
            url: "https://storage.example.com/documents/\(UUID().uuidString)"
        )
    }
    
    /// Delete document
    public func deleteDocument(documentId: String) async throws -> Bool {
        let response = try await apiClient.delete("/documents/\(documentId)")
        
        if let dict = response as? [String: Any] {
            return dict["success"] as? Bool ?? false
        }
        
        return false
    }
    
    // MARK: - Guarantor Requests
    
    /// Get pending guarantor requests for the current user
    public func getPendingGuarantorRequests() async throws -> [GuarantorRequest] {
        let response = try await apiClient.get("/guarantor-requests/pending")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseGuarantorRequest(from: $0) }
        }
        
        return []
    }
    
    /// Accept guarantor request
    public func acceptGuarantorRequest(requestId: String) async throws -> Bool {
        let response = try await apiClient.post("/guarantor-requests/\(requestId)/accept", body: nil)
        
        if let dict = response as? [String: Any] {
            return dict["success"] as? Bool ?? false
        }
        
        return false
    }
    
    /// Decline guarantor request
    public func declineGuarantorRequest(requestId: String, reason: String?) async throws -> Bool {
        var body: [String: Any] = [:]
        if let reason = reason {
            body["reason"] = reason
        }
        
        let response = try await apiClient.post("/guarantor-requests/\(requestId)/decline", body: body.isEmpty ? nil : body)
        
        if let dict = response as? [String: Any] {
            return dict["success"] as? Bool ?? false
        }
        
        return false
    }
    
    // MARK: - Support Tickets
    
    /// Get user's support tickets
    public func getSupportTickets() async throws -> [SupportTicket] {
        let response = try await apiClient.get("/support/tickets")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseSupportTicket(from: $0) }
        }
        
        return []
    }
    
    /// Create support ticket
    public func createSupportTicket(
        subject: String,
        description: String,
        category: TicketCategory,
        priority: TicketPriority
    ) async throws -> SupportTicket {
        let body: [String: Any] = [
            "subject": subject,
            "description": description,
            "category": category.rawValue,
            "priority": priority.rawValue
        ]
        
        let response = try await apiClient.post("/support/tickets", body: body)
        
        if let dict = response as? [String: Any] {
            return parseSupportTicket(from: dict)
        }
        
        throw ServerException(message: "Failed to create ticket")
    }
    
    /// Get ticket details
    public func getTicketDetails(ticketId: String) async throws -> SupportTicket {
        let response = try await apiClient.get("/support/tickets/\(ticketId)")
        
        if let dict = response as? [String: Any] {
            return parseSupportTicket(from: dict)
        }
        
        throw ServerException(message: "Failed to get ticket")
    }
    
    /// Get ticket messages
    public func getTicketMessages(ticketId: String) async throws -> [TicketMessage] {
        let response = try await apiClient.get("/support/tickets/\(ticketId)/messages")
        
        if let array = response as? [[String: Any]] {
            return array.map { parseTicketMessage(from: $0) }
        }
        
        return []
    }
    
    /// Reply to ticket
    public func replyToTicket(ticketId: String, message: String) async throws -> TicketMessage {
        let body: [String: Any] = ["message": message]
        let response = try await apiClient.post("/support/tickets/\(ticketId)/messages", body: body)
        
        if let dict = response as? [String: Any] {
            return parseTicketMessage(from: dict)
        }
        
        throw ServerException(message: "Failed to send message")
    }
    
    // MARK: - Monthly Contributions
    
    /// Get monthly contributions
    public func getMonthlyContributions(year: Int? = nil) async throws -> [MonthlyContribution] {
        var params: [String: Any] = [:]
        if let year = year {
            params["year"] = year
        }
        
        let response = try await apiClient.get("/contributions/monthly", queryParameters: params.isEmpty ? nil : params)
        
        if let array = response as? [[String: Any]] {
            return array.map { parseMonthlyContribution(from: $0) }
        }
        
        return []
    }
    
    // MARK: - Parsing Methods
    
    private func parseDashboardSummary(from dict: [String: Any]) -> DashboardSummary {
        return DashboardSummary(
            totalSavings: (dict["total_savings"] as? Double) ?? (dict["total_savings"] as? Int).map { Double($0) } ?? 0,
            totalContributions: (dict["total_contributions"] as? Double) ?? (dict["total_contributions"] as? Int).map { Double($0) } ?? 0,
            activeLoans: dict["active_loans"] as? Int ?? 0,
            pendingGuarantorRequests: dict["pending_guarantor_requests"] as? Int ?? 0,
            unreadNotifications: dict["unread_notifications"] as? Int ?? 0,
            unreadAnnouncements: dict["unread_announcements"] as? Int ?? 0,
            currentMonthContribution: (dict["current_month_contribution"] as? Double) ?? 0,
            nextPaymentDate: parseOptionalDate(dict["next_payment_date"]),
            nextPaymentAmount: dict["next_payment_amount"] as? Double
        )
    }
    
    private func parseAnnouncement(from dict: [String: Any]) -> Announcement {
        return Announcement(
            id: dict["id"] as? String ?? "",
            title: dict["title"] as? String ?? "",
            content: dict["content"] as? String ?? "",
            type: parseAnnouncementType(dict["type"] as? String ?? "general"),
            createdAt: parseDate(dict["created_at"]),
            expiresAt: parseOptionalDate(dict["expires_at"]),
            isRead: dict["is_read"] as? Bool ?? false,
            isPinned: dict["is_pinned"] as? Bool ?? false
        )
    }
    
    private func parseAnnouncementsResponse(from dict: [String: Any]) -> AnnouncementsResponse {
        let announcementsArray = dict["announcements"] as? [[String: Any]] ?? []
        return AnnouncementsResponse(
            announcements: announcementsArray.map { parseAnnouncement(from: $0) },
            unreadCount: dict["unread_count"] as? Int ?? 0,
            totalCount: dict["total_count"] as? Int ?? 0
        )
    }
    
    private func parseNotification(from dict: [String: Any]) -> AppNotification {
        return AppNotification(
            id: dict["id"] as? String ?? "",
            title: dict["title"] as? String ?? "",
            body: dict["body"] as? String ?? "",
            type: parseNotificationType(dict["type"] as? String ?? "general"),
            data: dict["data"] as? [String: String],
            createdAt: parseDate(dict["created_at"]),
            isRead: dict["is_read"] as? Bool ?? false
        )
    }
    
    private func parseNotificationsResponse(from dict: [String: Any]) -> NotificationsResponse {
        let notificationsArray = dict["notifications"] as? [[String: Any]] ?? []
        return NotificationsResponse(
            notifications: notificationsArray.map { parseNotification(from: $0) },
            unreadCount: dict["unread_count"] as? Int ?? 0,
            totalCount: dict["total_count"] as? Int ?? 0
        )
    }
    
    private func parseDocument(from dict: [String: Any]) -> Document {
        return Document(
            id: dict["id"] as? String ?? "",
            userId: dict["user_id"] as? String ?? "",
            type: parseDocumentType(dict["type"] as? String ?? "other"),
            name: dict["name"] as? String ?? "",
            url: dict["url"] as? String ?? "",
            fileSize: dict["file_size"] as? Int,
            mimeType: dict["mime_type"] as? String,
            status: parseDocumentStatus(dict["status"] as? String ?? "pending"),
            uploadedAt: parseDate(dict["uploaded_at"]),
            verifiedAt: parseOptionalDate(dict["verified_at"])
        )
    }
    
    private func parseGuarantorRequest(from dict: [String: Any]) -> GuarantorRequest {
        return GuarantorRequest(
            id: dict["id"] as? String ?? "",
            loanId: dict["loan_id"] as? String ?? "",
            borrowerId: dict["borrower_id"] as? String ?? "",
            borrowerName: dict["borrower_name"] as? String ?? "",
            borrowerPhone: dict["borrower_phone"] as? String,
            loanAmount: (dict["loan_amount"] as? Double) ?? (dict["loan_amount"] as? Int).map { Double($0) } ?? 0,
            loanType: dict["loan_type"] as? String ?? "",
            status: parseGuarantorRequestStatus(dict["status"] as? String ?? "pending"),
            createdAt: parseDate(dict["created_at"]),
            expiresAt: parseOptionalDate(dict["expires_at"])
        )
    }
    
    private func parseSupportTicket(from dict: [String: Any]) -> SupportTicket {
        return SupportTicket(
            id: dict["id"] as? String ?? "",
            userId: dict["user_id"] as? String ?? "",
            subject: dict["subject"] as? String ?? "",
            description: dict["description"] as? String ?? "",
            category: parseTicketCategory(dict["category"] as? String ?? "general"),
            priority: parseTicketPriority(dict["priority"] as? String ?? "medium"),
            status: parseTicketStatus(dict["status"] as? String ?? "open"),
            assignedTo: dict["assigned_to"] as? String,
            createdAt: parseDate(dict["created_at"]),
            updatedAt: parseDate(dict["updated_at"]),
            resolvedAt: parseOptionalDate(dict["resolved_at"])
        )
    }
    
    private func parseTicketMessage(from dict: [String: Any]) -> TicketMessage {
        return TicketMessage(
            id: dict["id"] as? String ?? "",
            ticketId: dict["ticket_id"] as? String ?? "",
            senderId: dict["sender_id"] as? String ?? "",
            senderName: dict["sender_name"] as? String ?? "",
            isFromSupport: dict["is_from_support"] as? Bool ?? false,
            message: dict["message"] as? String ?? "",
            createdAt: parseDate(dict["created_at"])
        )
    }
    
    private func parseMonthlyContribution(from dict: [String: Any]) -> MonthlyContribution {
        return MonthlyContribution(
            id: dict["id"] as? String ?? "",
            userId: dict["user_id"] as? String ?? "",
            month: dict["month"] as? String ?? "",
            year: dict["year"] as? Int ?? Calendar.current.component(.year, from: Date()),
            amount: (dict["amount"] as? Double) ?? 0,
            status: parseContributionStatus(dict["status"] as? String ?? "pending"),
            dueDate: parseDate(dict["due_date"]),
            paidAt: parseOptionalDate(dict["paid_at"]),
            createdAt: parseDate(dict["created_at"])
        )
    }
    
    // MARK: - Type Parsing
    
    private func parseAnnouncementType(_ type: String) -> AnnouncementType {
        switch type {
        case "loan": return .loan
        case "contribution": return .contribution
        case "event": return .event
        case "important": return .important
        default: return .general
        }
    }
    
    private func parseNotificationType(_ type: String) -> NotificationType {
        switch type {
        case "loan": return .loan
        case "contribution": return .contribution
        case "rollover": return .rollover
        case "guarantor": return .guarantor
        case "security": return .security
        case "announcement": return .announcement
        default: return .general
        }
    }
    
    private func parseDocumentType(_ type: String) -> DocumentType {
        switch type {
        case "national_id": return .nationalId
        case "passport": return .passport
        case "drivers_license": return .driversLicense
        case "voters_card": return .votersCard
        case "utility_bill": return .utilityBill
        case "bank_statement": return .bankStatement
        default: return .other
        }
    }
    
    private func parseDocumentStatus(_ status: String) -> DocumentStatus {
        switch status {
        case "verified": return .verified
        case "rejected": return .rejected
        case "expired": return .expired
        default: return .pending
        }
    }
    
    private func parseGuarantorRequestStatus(_ status: String) -> GuarantorRequestStatus {
        switch status {
        case "accepted": return .accepted
        case "declined": return .declined
        case "expired": return .expired
        case "released": return .released
        default: return .pending
        }
    }
    
    private func parseTicketCategory(_ category: String) -> TicketCategory {
        switch category {
        case "account": return .account
        case "loan": return .loan
        case "contribution": return .contribution
        case "technical": return .technical
        default: return .general
        }
    }
    
    private func parseTicketPriority(_ priority: String) -> TicketPriority {
        switch priority {
        case "low": return .low
        case "high": return .high
        case "urgent": return .urgent
        default: return .medium
        }
    }
    
    private func parseTicketStatus(_ status: String) -> TicketStatus {
        switch status {
        case "in_progress": return .inProgress
        case "resolved": return .resolved
        case "closed": return .closed
        case "escalated": return .escalated
        default: return .open
        }
    }
    
    private func parseContributionStatus(_ status: String) -> ContributionStatus {
        switch status {
        case "completed": return .completed
        case "failed": return .failed
        case "skipped": return .skipped
        case "late": return .late
        default: return .pending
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