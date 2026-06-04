import Foundation

// MARK: - Referral Model

public struct Referral: Codable, Equatable, Identifiable {
    public let id: String
    public let referrerId: String
    public let referrerName: String
    public let referredId: String
    public let referredName: String
    public let referralCode: String
    public var confirmed: Bool
    public var isFlagged: Bool
    public let flaggedReason: String?
    public let confirmationDate: Date?
    public let lockInEndDate: Date?
    public var tierBonusPercent: Double
    public var bonusConsumed: Bool
    public let bonusUsedLoanId: String?
    public let createdAt: Date
    public let updatedAt: Date
    
    // Qualification fields
    public var kycVerified: Bool
    public var savingsCriteriaMet: Bool
    public var consecutiveSavingsMonths: Int
    public var totalSavingsAmount: Double
    public let minimumSavingsDate: Date?
    
    // Tier configuration
    public static let tierThresholds: [Int: Double] = [
        2: 2.0,
        4: 3.0,
        6: 4.0
    ]
    
    public static let maxBonusPercent: Double = 4.0
    public static let lockInDays: Int = 30
    public static let minimumSavingsMonths: Int = 3
    
    public init(
        id: String,
        referrerId: String,
        referrerName: String,
        referredId: String,
        referredName: String,
        referralCode: String,
        confirmed: Bool = false,
        isFlagged: Bool = false,
        flaggedReason: String? = nil,
        confirmationDate: Date? = nil,
        lockInEndDate: Date? = nil,
        tierBonusPercent: Double = 0,
        bonusConsumed: Bool = false,
        bonusUsedLoanId: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        kycVerified: Bool = false,
        savingsCriteriaMet: Bool = false,
        consecutiveSavingsMonths: Int = 0,
        totalSavingsAmount: Double = 0,
        minimumSavingsDate: Date? = nil
    ) {
        self.id = id
        self.referrerId = referrerId
        self.referrerName = referrerName
        self.referredId = referredId
        self.referredName = referredName
        self.referralCode = referralCode
        self.confirmed = confirmed
        self.isFlagged = isFlagged
        self.flaggedReason = flaggedReason
        self.confirmationDate = confirmationDate
        self.lockInEndDate = lockInEndDate
        self.tierBonusPercent = tierBonusPercent
        self.bonusConsumed = bonusConsumed
        self.bonusUsedLoanId = bonusUsedLoanId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.kycVerified = kycVerified
        self.savingsCriteriaMet = savingsCriteriaMet
        self.consecutiveSavingsMonths = consecutiveSavingsMonths
        self.totalSavingsAmount = totalSavingsAmount
        self.minimumSavingsDate = minimumSavingsDate
    }
    
    public static func calculateTierBonus(confirmedReferralCount: Int) -> Double {
        if confirmedReferralCount >= 6 { return maxBonusPercent }
        if confirmedReferralCount >= 4 { return 3.0 }
        if confirmedReferralCount >= 2 { return 2.0 }
        return 0
    }
    
    public var isLockInComplete: Bool {
        guard let lockInEndDate = lockInEndDate else { return false }
        return Date() > lockInEndDate
    }
    
    public var isBonusAvailable: Bool {
        return confirmed && !bonusConsumed && !isFlagged && isLockInComplete
    }
    
    public var tierDescription: String {
        if tierBonusPercent >= 4.0 { return "Gold Tier (4% OFF)" }
        if tierBonusPercent >= 3.0 { return "Silver Tier (3% OFF)" }
        if tierBonusPercent >= 2.0 { return "Bronze Tier (2% OFF)" }
        return "No Bonus Yet"
    }
}

// MARK: - Referral Summary

public struct ReferralSummary: Codable, Equatable {
    public let userId: String
    public let referralCode: String
    public let pendingReferrals: Int
    public let confirmedReferrals: Int
    public let totalReferrals: Int
    public let currentTierBonus: Double
    public let currentTierDescription: String
    public let isBonusAvailable: Bool
    public let nextBonusUnlockDate: Date?
    public let recentReferrals: [Referral]
    
    public init(
        userId: String,
        referralCode: String,
        pendingReferrals: Int,
        confirmedReferrals: Int,
        totalReferrals: Int,
        currentTierBonus: Double,
        currentTierDescription: String,
        isBonusAvailable: Bool,
        nextBonusUnlockDate: Date? = nil,
        recentReferrals: [Referral] = []
    ) {
        self.userId = userId
        self.referralCode = referralCode
        self.pendingReferrals = pendingReferrals
        self.confirmedReferrals = confirmedReferrals
        self.totalReferrals = totalReferrals
        self.currentTierBonus = currentTierBonus
        self.currentTierDescription = currentTierDescription
        self.isBonusAvailable = isBonusAvailable
        self.nextBonusUnlockDate = nextBonusUnlockDate
        self.recentReferrals = recentReferrals
    }
    
    public var referralsToNextTier: Int {
        if currentTierBonus >= 4.0 { return 0 }
        if currentTierBonus >= 3.0 { return max(6 - confirmedReferrals, 0) }
        if currentTierBonus >= 2.0 { return max(4 - confirmedReferrals, 0) }
        return max(2 - confirmedReferrals, 0)
    }
    
    public var progressToNextTier: Double {
        if currentTierBonus >= 4.0 { return 1.0 }
        let target = currentTierBonus >= 3.0 ? 6.0 : (currentTierBonus >= 2.0 ? 4.0 : 2.0)
        return min(Double(confirmedReferrals) / target, 1.0)
    }
}

// MARK: - Loan Interest Calculation

public struct LoanInterestCalculation: Codable, Equatable {
    public let loanType: String
    public let baseInterestRate: Double
    public let referralBonusPercent: Double
    public let effectiveInterestRate: Double
    public let loanAmount: Double
    public let tenureMonths: Int
    public let monthlyRepaymentBeforeBonus: Double
    public let monthlyRepaymentAfterBonus: Double
    public let totalSavingsFromBonus: Double
    public let minimumInterestFloor: Double
    public let bonusApplied: Bool
    public let bonusNotAppliedReason: String?
    
    public static let minimumInterestFloors: [String: Double] = [
        "Quick Loan": 5.0,
        "Flexi Loan": 6.0,
        "Emergency Loan": 7.0,
        "Business Loan": 8.0
    ]
    
    public init(
        loanType: String,
        baseInterestRate: Double,
        referralBonusPercent: Double,
        effectiveInterestRate: Double,
        loanAmount: Double,
        tenureMonths: Int,
        monthlyRepaymentBeforeBonus: Double,
        monthlyRepaymentAfterBonus: Double,
        totalSavingsFromBonus: Double,
        minimumInterestFloor: Double,
        bonusApplied: Bool = true,
        bonusNotAppliedReason: String? = nil
    ) {
        self.loanType = loanType
        self.baseInterestRate = baseInterestRate
        self.referralBonusPercent = referralBonusPercent
        self.effectiveInterestRate = effectiveInterestRate
        self.loanAmount = loanAmount
        self.tenureMonths = tenureMonths
        self.monthlyRepaymentBeforeBonus = monthlyRepaymentBeforeBonus
        self.monthlyRepaymentAfterBonus = monthlyRepaymentAfterBonus
        self.totalSavingsFromBonus = totalSavingsFromBonus
        self.minimumInterestFloor = minimumInterestFloor
        self.bonusApplied = bonusApplied
        self.bonusNotAppliedReason = bonusNotAppliedReason
    }
    
    public static func calculate(
        loanType: String,
        baseInterestRate: Double,
        referralBonusPercent: Double,
        loanAmount: Double,
        tenureMonths: Int,
        bonusAvailable: Bool = true,
        bonusNotAppliedReason: String? = nil
    ) -> LoanInterestCalculation {
        let minimumFloor = minimumInterestFloors[loanType] ?? 5.0
        
        var bonusApplied = bonusAvailable && referralBonusPercent > 0
        var reason = bonusNotAppliedReason
        
        if !bonusApplied && reason == nil && !bonusAvailable {
            reason = "Bonus not yet available"
        }
        
        let effectiveRate = bonusApplied
            ? max(minimumFloor, baseInterestRate - referralBonusPercent)
            : baseInterestRate
        
        let monthlyRate = effectiveRate / 100 / 12
        let emiAfterBonus = calculateEMI(principal: loanAmount, rate: monthlyRate, months: tenureMonths)
        
        let monthlyRateBefore = baseInterestRate / 100 / 12
        let emiBeforeBonus = calculateEMI(principal: loanAmount, rate: monthlyRateBefore, months: tenureMonths)
        
        let totalSavings = (emiBeforeBonus - emiAfterBonus) * Double(tenureMonths)
        
        return LoanInterestCalculation(
            loanType: loanType,
            baseInterestRate: baseInterestRate,
            referralBonusPercent: referralBonusPercent,
            effectiveInterestRate: effectiveRate,
            loanAmount: loanAmount,
            tenureMonths: tenureMonths,
            monthlyRepaymentBeforeBonus: emiBeforeBonus,
            monthlyRepaymentAfterBonus: emiAfterBonus,
            totalSavingsFromBonus: totalSavings,
            minimumInterestFloor: minimumFloor,
            bonusApplied: bonusApplied,
            bonusNotAppliedReason: reason
        )
    }
    
    private static func calculateEMI(principal: Double, rate: Double, months: Int) -> Double {
        if rate == 0 { return principal / Double(months) }
        let factor = pow(1 + rate, Double(months))
        return principal * rate * factor / (factor - 1)
    }
}

// MARK: - Share Link Response

public struct ShareLinkResponse: Codable, Equatable {
    public let success: Bool
    public let shareLink: String
    public let referralCode: String
    
    public init(success: Bool, shareLink: String, referralCode: String) {
        self.success = success
        self.shareLink = shareLink
        self.referralCode = referralCode
    }
}

// MARK: - Apply Bonus Request

public struct ApplyBonusRequest: Codable {
    public let loanId: String
    public let loanType: String
    public let loanAmount: Double
    public let tenureMonths: Int
    
    public init(loanId: String, loanType: String, loanAmount: Double, tenureMonths: Int) {
        self.loanId = loanId
        self.loanType = loanType
        self.loanAmount = loanAmount
        self.tenureMonths = tenureMonths
    }
}

// MARK: - Apply Bonus Response

public struct ApplyBonusResponse: Codable {
    public let success: Bool
    public let message: String?
    public let bonusAmount: Double?
    public let newInterestRate: Double?
    public let newMonthlyRepayment: Double?
    public let loanId: String
    
    public init(
        success: Bool,
        message: String? = nil,
        bonusAmount: Double? = nil,
        newInterestRate: Double? = nil,
        newMonthlyRepayment: Double? = nil,
        loanId: String
    ) {
        self.success = success
        self.message = message
        self.bonusAmount = bonusAmount
        self.newInterestRate = newInterestRate
        self.newMonthlyRepayment = newMonthlyRepayment
        self.loanId = loanId
    }
}

// MARK: - Interest Calculation Request

public struct InterestCalculationRequest: Codable {
    public let loanType: String
    public let loanAmount: Double
    public let tenureMonths: Int
    
    public init(loanType: String, loanAmount: Double, tenureMonths: Int) {
        self.loanType = loanType
        self.loanAmount = loanAmount
        self.tenureMonths = tenureMonths
    }
}

// MARK: - Referral Register Request

public struct ReferralRegisterRequest: Codable {
    public let referralCode: String
    public let referredUserId: String
    public let referredUserName: String
    
    public init(referralCode: String, referredUserId: String, referredUserName: String) {
        self.referralCode = referralCode
        self.referredUserId = referredUserId
        self.referredUserName = referredUserName
    }
}