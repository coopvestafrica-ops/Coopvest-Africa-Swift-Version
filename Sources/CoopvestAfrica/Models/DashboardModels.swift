import Foundation

/// Announcement Model
public struct Announcement: Codable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let content: String
    public let type: AnnouncementType
    public let createdAt: Date
    public let expiresAt: Date?
    public var isRead: Bool
    public var isPinned: Bool
    
    public init(
        id: String,
        title: String,
        content: String,
        type: AnnouncementType = .general,
        createdAt: Date = Date(),
        expiresAt: Date? = nil,
        isRead: Bool = false,
        isPinned: Bool = false
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.type = type
        self.createdAt = createdAt
        self.expiresAt = expiresAt
        self.isRead = isRead
        self.isPinned = isPinned
    }
    
    public var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }
}

/// Announcement Type
public enum AnnouncementType: String, Codable {
    case general
    case loan
    case contribution
    case event
    case important
    
    public var displayName: String {
        switch self {
        case .general: return "General"
        case .loan: return "Loan"
        case .contribution: return "Contribution"
        case .event: return "Event"
        case .important: return "Important"
        }
    }
    
    public var iconName: String {
        switch self {
        case .general: return "info.circle"
        case .loan: return "banknote"
        case .contribution: return "dollarsign.circle"
        case .event: return "calendar"
        case .important: return "exclamationmark.triangle"
        }
    }
}

/// Announcements Response
public struct AnnouncementsResponse: Codable, Equatable {
    public let announcements: [Announcement]
    public let unreadCount: Int
    public let totalCount: Int
    
    public init(
        announcements: [Announcement] = [],
        unreadCount: Int = 0,
        totalCount: Int = 0
    ) {
        self.announcements = announcements
        self.unreadCount = unreadCount
        self.totalCount = totalCount
    }
}

/// Notification Model
public struct AppNotification: Codable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let body: String
    public let type: NotificationType
    public let data: [String: String]?
    public let createdAt: Date
    public var isRead: Bool
    
    public init(
        id: String,
        title: String,
        body: String,
        type: NotificationType = .general,
        data: [String: String]? = nil,
        createdAt: Date = Date(),
        isRead: Bool = false
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.type = type
        self.data = data
        self.createdAt = createdAt
        self.isRead = isRead
    }
}

/// Notification Type
public enum NotificationType: String, Codable {
    case general
    case loan
    case contribution
    case rollover
    case guarantor
    case security
    case announcement
    
    public var iconName: String {
        switch self {
        case .general: return "bell"
        case .loan: return "banknote"
        case .contribution: return "dollarsign.circle"
        case .rollover: return "arrow.2.circlepath"
        case .guarantor: return "person.2"
        case .security: return "lock.shield"
        case .announcement: return "megaphone"
        }
    }
}

/// Notifications Response
public struct NotificationsResponse: Codable, Equatable {
    public let notifications: [AppNotification]
    public let unreadCount: Int
    public let totalCount: Int
    
    public init(
        notifications: [AppNotification] = [],
        unreadCount: Int = 0,
        totalCount: Int = 0
    ) {
        self.notifications = notifications
        self.unreadCount = unreadCount
        self.totalCount = totalCount
    }
}

/// Document Type
public enum DocumentType: String, Codable {
    case nationalId = "national_id"
    case passport
    case driversLicense = "drivers_license"
    case votersCard = "voters_card"
    case utilityBill = "utility_bill"
    case bankStatement = "bank_statement"
    case other
    
    public var displayName: String {
        switch self {
        case .nationalId: return "National ID"
        case .passport: return "Passport"
        case .driversLicense: return "Driver's License"
        case .votersCard: return "Voter's Card"
        case .utilityBill: return "Utility Bill"
        case .bankStatement: return "Bank Statement"
        case .other: return "Other"
        }
    }
}

/// Document Model
public struct Document: Codable, Equatable, Identifiable {
    public let id: String
    public let userId: String
    public let type: DocumentType
    public let name: String
    public let url: String
    public let fileSize: Int?
    public let mimeType: String?
    public let status: DocumentStatus
    public let uploadedAt: Date
    public let verifiedAt: Date?
    
    public init(
        id: String,
        userId: String,
        type: DocumentType,
        name: String,
        url: String,
        fileSize: Int? = nil,
        mimeType: String? = nil,
        status: DocumentStatus = .pending,
        uploadedAt: Date = Date(),
        verifiedAt: Date? = nil
    ) {
        self.id = id
        self.userId = userId
        self.type = type
        self.name = name
        self.url = url
        self.fileSize = fileSize
        self.mimeType = mimeType
        self.status = status
        self.uploadedAt = uploadedAt
        self.verifiedAt = verifiedAt
    }
}

/// Document Status
public enum DocumentStatus: String, Codable {
    case pending
    case verified
    case rejected
    case expired
    
    public var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .verified: return "Verified"
        case .rejected: return "Rejected"
        case .expired: return "Expired"
        }
    }
}

/// Guarantor Request Model
public struct GuarantorRequest: Codable, Equatable, Identifiable {
    public let id: String
    public let loanId: String
    public let borrowerId: String
    public let borrowerName: String
    public let borrowerPhone: String?
    public let loanAmount: Double
    public let loanType: String
    public let status: GuarantorRequestStatus
    public let createdAt: Date
    public let expiresAt: Date?
    
    public init(
        id: String,
        loanId: String,
        borrowerId: String,
        borrowerName: String,
        borrowerPhone: String? = nil,
        loanAmount: Double,
        loanType: String,
        status: GuarantorRequestStatus = .pending,
        createdAt: Date = Date(),
        expiresAt: Date? = nil
    ) {
        self.id = id
        self.loanId = loanId
        self.borrowerId = borrowerId
        self.borrowerName = borrowerName
        self.borrowerPhone = borrowerPhone
        self.loanAmount = loanAmount
        self.loanType = loanType
        self.status = status
        self.createdAt = createdAt
        self.expiresAt = expiresAt
    }
    
    public var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }
}

/// Guarantor Request Status
public enum GuarantorRequestStatus: String, Codable {
    case pending
    case accepted
    case declined
    case expired
    case released
    
    public var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .accepted: return "Accepted"
        case .declined: return "Declined"
        case .expired: return "Expired"
        case .released: return "Released"
        }
    }
}

/// Support Ticket Model
public struct SupportTicket: Codable, Equatable, Identifiable {
    public let id: String
    public let userId: String
    public let subject: String
    public let description: String
    public let category: TicketCategory
    public let priority: TicketPriority
    public let status: TicketStatus
    public let assignedTo: String?
    public let createdAt: Date
    public let updatedAt: Date
    public let resolvedAt: Date?
    
    public init(
        id: String,
        userId: String,
        subject: String,
        description: String,
        category: TicketCategory,
        priority: TicketPriority = .medium,
        status: TicketStatus = .open,
        assignedTo: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        resolvedAt: Date? = nil
    ) {
        self.id = id
        self.userId = userId
        self.subject = subject
        self.description = description
        self.category = category
        self.priority = priority
        self.status = status
        self.assignedTo = assignedTo
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.resolvedAt = resolvedAt
    }
}

/// Ticket Category
public enum TicketCategory: String, Codable {
    case account
    case loan
    case contribution
    case technical
    case general
    
    public var displayName: String {
        switch self {
        case .account: return "Account"
        case .loan: return "Loan"
        case .contribution: return "Contribution"
        case .technical: return "Technical"
        case .general: return "General"
        }
    }
}

/// Ticket Priority
public enum TicketPriority: String, Codable {
    case low
    case medium
    case high
    case urgent
    
    public var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        case .urgent: return "Urgent"
        }
    }
}

/// Ticket Status
public enum TicketStatus: String, Codable {
    case open
    case inProgress = "in_progress"
    case resolved
    case closed
    case escalated
    
    public var displayName: String {
        switch self {
        case .open: return "Open"
        case .inProgress: return "In Progress"
        case .resolved: return "Resolved"
        case .closed: return "Closed"
        case .escalated: return "Escalated"
        }
    }
}

/// Ticket Message
public struct TicketMessage: Codable, Equatable, Identifiable {
    public let id: String
    public let ticketId: String
    public let senderId: String
    public let senderName: String
    public let isFromSupport: Bool
    public let message: String
    public let createdAt: Date
    
    public init(
        id: String,
        ticketId: String,
        senderId: String,
        senderName: String,
        isFromSupport: Bool,
        message: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.ticketId = ticketId
        self.senderId = senderId
        self.senderName = senderName
        self.isFromSupport = isFromSupport
        self.message = message
        self.createdAt = createdAt
    }
}

/// Monthly Contribution
public struct MonthlyContribution: Codable, Equatable, Identifiable {
    public let id: String
    public let userId: String
    public let month: String
    public let year: Int
    public let amount: Double
    public let status: ContributionStatus
    public let dueDate: Date
    public let paidAt: Date?
    public let createdAt: Date
    
    public init(
        id: String,
        userId: String,
        month: String,
        year: Int,
        amount: Double,
        status: ContributionStatus = .pending,
        dueDate: Date,
        paidAt: Date? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.month = month
        self.year = year
        self.amount = amount
        self.status = status
        self.dueDate = dueDate
        self.paidAt = paidAt
        self.createdAt = createdAt
    }
}

/// Contribution Status
public enum ContributionStatus: String, Codable {
    case pending
    case completed
    case failed
    case skipped
    case late
    
    public var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .completed: return "Completed"
        case .failed: return "Failed"
        case .skipped: return "Skipped"
        case .late: return "Late"
        }
    }
}

/// Dashboard Summary
public struct DashboardSummary: Codable, Equatable {
    public let totalSavings: Double
    public let totalContributions: Double
    public let activeLoans: Int
    public let pendingGuarantorRequests: Int
    public let unreadNotifications: Int
    public let unreadAnnouncements: Int
    public let currentMonthContribution: Double
    public let nextPaymentDate: Date?
    public let nextPaymentAmount: Double?
    
    public init(
        totalSavings: Double = 0,
        totalContributions: Double = 0,
        activeLoans: Int = 0,
        pendingGuarantorRequests: Int = 0,
        unreadNotifications: Int = 0,
        unreadAnnouncements: Int = 0,
        currentMonthContribution: Double = 0,
        nextPaymentDate: Date? = nil,
        nextPaymentAmount: Double? = nil
    ) {
        self.totalSavings = totalSavings
        self.totalContributions = totalContributions
        self.activeLoans = activeLoans
        self.pendingGuarantorRequests = pendingGuarantorRequests
        self.unreadNotifications = unreadNotifications
        self.unreadAnnouncements = unreadAnnouncements
        self.currentMonthContribution = currentMonthContribution
        self.nextPaymentDate = nextPaymentDate
        self.nextPaymentAmount = nextPaymentAmount
    }
}