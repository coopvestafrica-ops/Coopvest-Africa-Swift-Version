# Coopvest Africa Swift SDK

A Swift library for Coopvest Africa cooperative financial services platform. This SDK provides models, services, and view models for building iOS/macOS applications.

## Features

- **Secure Authentication** - Login, registration, password reset with Supabase integration
- **Wallet Management** - Balance tracking, contributions, withdrawals, and transactions
- **Loan Applications** - Apply for loans, track status, manage guarantors
- **KYC Submission** - Document upload, identity verification
- **Savings Goals** - Create and track savings targets
- **QR Code Support** - Guarantor verification via QR codes

## Requirements

- Swift 5.9+
- iOS 15.0+ or macOS 12.0+

## Installation

### Swift Package Manager

Add the following to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/coopvestafrica-ops/Coopvest-Africa-Swift-Version.git", from: "1.0.0"),
]
```

Or add it directly in Xcode:
1. File > Add Packages
2. Enter: `https://github.com/coopvestafrica-ops/Coopvest-Africa-Swift-Version`
3. Select the version you want to use
4. Click Add Package

## Usage

### Initialization

```swift
import CoopvestAfrica

// Initialize with production environment
CoopvestAfrica.initialize()

// Or configure manually
CoopvestAfrica.configure(environment: .production)
```

### Authentication

```swift
import CoopvestAfrica

// Login
let authService = AuthService.shared
let response = try await authService.login(
    email: "user@example.com",
    password: "password"
)
print("Logged in as \(response.user.name)")

// Register
let registerResponse = try await authService.register(
    email: "new@example.com",
    password: "securePassword123",
    name: "John Doe",
    phone: "+2348012345678"
)

// Logout
try await authService.logout()
```

### Wallet Operations

```swift
import CoopvestAfrica

let walletService = WalletService.shared

// Get wallet
let wallet = try await walletService.getWallet()
print("Balance: \(wallet.formattedBalance)")

// Get transactions
let transactions = try await walletService.getTransactions(limit: 50)

// Make contribution
let transaction = try await walletService.makeContribution(
    amount: 10000,
    paymentMethod: "bank_transfer"
)

// Create savings goal
let goal = try await walletService.createSavingsGoal(
    name: "Emergency Fund",
    targetAmount: 500000,
    monthlyContribution: 25000,
    targetDate: Calendar.current.date(byAdding: .month, value: 20, to: Date())!
)
```

### Loan Operations

```swift
import CoopvestAfrica

let loanService = LoanService.shared

// Get loans
let loans = try await loanService.getLoans()

// Apply for loan
let loan = try await loanService.applyForLoan(
    amount: 100000,
    tenure: 6,
    purpose: "Emergency expenses",
    type: "Emergency Loan"
)

// Check eligibility
let eligibility = try await loanService.calculateEligibility()
print("Max loan amount: \(eligibility.maxAmount.formattedAsCurrency())")

// Get guarantors
let guarantors = try await loanService.getGuarantors(loanId: loan.id)

// Verify guarantor
let guarantor = try await loanService.verifyGuarantor(
    loanId: loan.id,
    guarantorToken: "qr-token-from-scan"
)

// Check rollover eligibility
let rollover = try await loanService.checkRolloverEligibility(loanId: loan.id)
```

### View Models (SwiftUI)

```swift
import CoopvestAfrica
import SwiftUI

struct ContentView: View {
    @StateObject private var authViewModel = AuthViewModelFactory.create()
    
    var body: some View {
        Group {
            if authViewModel.state.isAuthenticated {
                HomeView()
            } else {
                LoginView()
            }
        }
    }
}
```

### KYC Submission

```swift
import CoopvestAfrica

let kycService = KYCService.shared

// Submit KYC
let submission = KYCSubmission(
    userId: userId,
    firstName: "John",
    lastName: "Doe",
    dateOfBirth: "1990-01-15",
    gender: "male",
    address: "123 Main Street",
    city: "Lagos",
    state: "Lagos",
    country: "Nigeria",
    occupation: "Software Engineer",
    employerName: "Tech Corp",
    employmentStatus: "employed",
    monthlyIncome: 500000,
    idType: "national_id",
    idNumber: "NIN123456789",
    bankName: "First Bank",
    accountNumber: "1234567890",
    accountHolderName: "John Doe"
)

let success = try await kycService.submitKYC(submission: submission)

// Get KYC status
let status = try await kycService.getKYCStatus()
```

## Configuration

### App Configuration

```swift
// Access configuration values
print(AppConfig.appName) // "Coopvest Africa"
print(AppConfig.apiBaseUrl)
print(AppConfig.supabaseUrl)

// Check feature flags
if AppConfig.enableBiometric {
    // Enable biometric auth
}
```

### Environment Configuration

```swift
// Development
CoopvestAfrica.configure(environment: .dev)

// Staging
CoopvestAfrica.configure(environment: .staging)

// Production
CoopvestAfrica.configure(environment: .production)
```

## Models

### User Model

```swift
let user = User(
    id: "123",
    email: "user@example.com",
    name: "John Doe",
    kycStatus: "approved",
    membershipStatus: "active"
)

// Check eligibility
if user.isEligibleForLoan(requiredMonths: 6) {
    // User can apply for loans
}
```

### Loan Model

```swift
let loan = Loan(
    id: "loan-123",
    userId: "user-123",
    type: "Personal Loan",
    amount: 100000,
    tenure: 6,
    interestRate: 10,
    monthlyRepayment: 18333.33,
    totalRepayment: 110000,
    status: "pending",
    guarantorsAccepted: 2,
    guarantorsRequired: 3
)
```

### Wallet Model

```swift
let wallet = Wallet(
    id: "wallet-123",
    userId: "user-123",
    balance: 50000,
    totalContributions: 500000,
    totalSavings: 500000,
    pendingContributions: 5000,
    availableForWithdrawal: 45000
)
```

## Security

- Tokens are securely stored in the iOS Keychain
- API requests use HTTPS
- Session timeout is configurable
- Biometric authentication support

## Error Handling

```swift
import CoopvestAfrica

do {
    let response = try await authService.login(email: email, password: password)
} catch let error as AuthException {
    print("Authentication failed: \(error.message)")
} catch let error as NetworkException {
    print("Network error: \(error.message)")
} catch let error as ServerException {
    print("Server error: \(error.message)")
}
```

## License

This project is proprietary and confidential. All rights reserved by Coopvest Africa.

## Support

For support, email support@coopvestafrica.org or visit https://coopvestafrica.org