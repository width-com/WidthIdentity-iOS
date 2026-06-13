# WIDTH Identity Verification iOS SDK

Version: `1.0.5`

A drop-in SDK for the WIDTH identity verification flow (KYC/KYB). You import one
module and call one entry point; the SDK presents the full capture / liveness /
review UI and returns a single result.

## Requirements

- Xcode 16 or later
- iOS 16.0+ deployment target
- Swift Package Manager or CocoaPods

## Installation

Use Swift Package Manager or CocoaPods.

### Option A — Swift Package Manager

In Xcode: *File → Add Package Dependencies…* and enter
`https://github.com/width-com/WidthIdentity-iOS.git`, or in your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/width-com/WidthIdentity-iOS.git", from: "1.0.5"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "WidthIdentity", package: "WidthIdentity-iOS"),
    ]),
]
```

### Option B — CocoaPods

`WidthIdentity` is published to WIDTH's private Specs repo, so declare that
source in your `Podfile`:

```ruby
source 'https://github.com/width-com/Specs.git'
source 'https://cdn.cocoapods.org/'   # default trunk, for any public pods

target 'YourApp' do
  pod 'WidthIdentity', '~> 1.0.5'
end
```

Then `pod install`.

## Info.plist permissions

```xml
<!-- Required: document capture and liveness -->
<key>NSCameraUsageDescription</key>
<string>Used to capture identity documents and complete the liveness check.</string>

<!-- Required: document verification records background audio (anti-fraud) -->
<key>NSMicrophoneUsageDescription</key>
<string>Used to record background audio during document verification to help prevent fraud.</string>

<!-- Optional: only if you let users pick a document image from the photo
     library. The SDK uses the system PhotosPicker, which does not strictly
     require this key. -->
<key>NSPhotoLibraryUsageDescription</key>
<string>Used to select identity document images.</string>
```

`NSCameraUsageDescription` and `NSMicrophoneUsageDescription` are both
mandatory — the document-scan flow records background audio as an anti-fraud
measure, so the app **crashes at runtime without the microphone key**. There
is no SDK environment Info.plist key.

## Present the verification flow

`import WidthIdentity` exposes two equivalent entry styles — use whichever you
prefer. Both drive the identical verification UI.

### Direct input (UIKit)

```swift
import UIKit
import WidthIdentity

final class ViewController: UIViewController {
    func startVerification() throws {
        let input = try VerificationInput(
            credentials: CredentialsConfig(
                appId:    "YOUR_APP_ID",
                apiKey:   "YOUR_API_KEY",
                domain:   "YOUR_DOMAIN",
                sdkToken: "YOUR_SDK_TOKEN"
            ),
            customer: CustomerConfig(
                // Both customerId and email are required and must be non-empty.
                customerId: "user-123",
                email:      "user@example.com"
            )
        )

        WIDTHVerification.present(from: self, input: input) { result in
            switch result {
            case .completed(let id, let decision):  // .approved / .rejected / .review
                print("done:", id, decision)
            case .waiting(let id):                  print("waiting:", id)
            case .dismissed(let id):                print("dismissed:", id ?? "(no execution)")
            case .cancelled(let id):                print("cancelled:", id)
            case .failed(let code, let message, _): print("failed:", code, message)
            }
        }
    }
}
```

### Direct input (SwiftUI)

```swift
import SwiftUI
import WidthIdentity

struct ContentView: View {
    @State private var presenting = false
    @State private var customerId = ""
    @State private var email = ""

    var body: some View {
        Button("Verify") { presenting = true }
            .widthVerification(isPresented: $presenting, input: {
                // Lazy closure — built only when the cover is about to present.
                try VerificationInput(
                    credentials: CredentialsConfig(
                        appId: "YOUR_APP_ID", apiKey: "YOUR_API_KEY",
                        domain: "YOUR_DOMAIN", sdkToken: "YOUR_SDK_TOKEN"
                    ),
                    customer: CustomerConfig(customerId: customerId, email: email)
                )
            }) { result in
                // If the input closure throws, you'll receive
                // .failed(code: "W-INIT-410", ...) here.
            }
    }
}
```

### Sumsub-style entry (alternative)

If your team is migrating from Sumsub, `WIDTHMobileSDK` offers the same call shape
as Sumsub's native iOS SDK — construct, set properties / handlers, then `present`:

```swift
import WidthIdentity

let sdk = WIDTHMobileSDK(accessToken: "YOUR_SDK_TOKEN")   // RiskSec sdkToken
sdk.credentials = .init(appId: "YOUR_APP_ID", apiKey: "YOUR_API_KEY", domain: "YOUR_DOMAIN")
sdk.applicant   = .init(customerId: "user-123", email: "user@example.com")
sdk.dayNightMode = .night                                 // optional; omit to follow the system

sdk.verificationHandler { isApproved in
    print(isApproved ? "approved" : "finally rejected")
}
sdk.onStatusDidChange { sdk, _ in
    print("status:", sdk.status, "exec:", sdk.executionId ?? "-")
    if let fail = sdk.failReason { print("failed:", fail.code, fail.message) }
}
sdk.onEvent { _, event in /* INFO/WARN/ERROR lifecycle log */ }   // optional

sdk.present(from: self)
```

SwiftUI:

```swift
Button("Verify") { presenting = true }
    .widthMobileSDK(isPresented: $presenting) {
        let sdk = WIDTHMobileSDK(accessToken: "YOUR_SDK_TOKEN")
        sdk.credentials = .init(appId: "YOUR_APP_ID", apiKey: "YOUR_API_KEY", domain: "YOUR_DOMAIN")
        sdk.applicant   = .init(customerId: customerId, email: email)
        sdk.verificationHandler { isApproved in /* ... */ }
        return sdk
    }
```

Notes (form-similar, not mechanically identical):
- `accessToken` carries the RiskSec `sdkToken`; the other credentials are set via
  `sdk.credentials` / `sdk.applicant` (Sumsub bakes these into a backend token; we don't).
- Invalid configuration (missing credentials / applicant) surfaces as
  `sdk.status == .failed` with `sdk.failReason` — there is no `isReady` pre-check, and
  no `tokenExpirationHandler` (we have no token-refresh loop).

## Event logging (optional)

Direct-input entry takes an `SdkEventLogger` to receive SDK lifecycle events
(INFO / WARN / ERROR) in your own pipeline (Crashlytics, DataDog, etc.); PII is
redacted before the callback fires. (The Sumsub-style entry exposes the same stream
via `sdk.onEvent`.)

```swift
final class MyLogger: SdkEventLogger {
    func onEvent(level: SdkLogLevel, tag: String, message: String, error: Error?) {
        // forward to your logging backend
    }
}

let input = try VerificationInput(credentials: ..., customer: ..., eventLogger: MyLogger())
```

## Results

### Direct-input `VerificationResult`

| Case | When |
|---|---|
| `.completed(executionId, .approved)` | Server approved |
| `.completed(executionId, .rejected)` | Server rejected |
| `.completed(executionId, .review)` | Submission is under manual review out-of-band |
| `.waiting(executionId)` | Await server notification for the final decision |
| `.dismissed(executionId?)` | User exited intending to return later (resumable); `executionId` is `nil` if the workflow had not started |
| `.cancelled(executionId)` | User explicitly discarded the verification; execution destroyed, **not resumable** |
| `.failed(code, message, executionId?)` | Internal error |

### Sumsub-style entry

- `verificationHandler { (isApproved: Bool) }` — fires on the final approve/reject decision.
- `sdk.status` (`WIDTHStatus`): `.approved`, `.finallyRejected`, `.pending` (manual review),
  `.incomplete` (mid-flow exit / waiting, resumable), `.cancelled` (destroyed), `.failed`.
- `sdk.failReason` (`WIDTHException`) when `.failed`: one of `.initialization`, `.network`,
  `.api`, `.permission`, `.workflow`, `.unknown` — each exposing `code` and `message`.

## Public API

| Symbol | Purpose |
|---|---|
| `WIDTHVerification.present(from:input:completion:)` | UIKit native entry point |
| `View.widthVerification(isPresented:input:onResult:)` | SwiftUI native entry point |
| `WIDTHMobileSDK(accessToken:)` + `credentials`/`applicant` + `present(from:)` | UIKit Sumsub-style entry |
| `View.widthMobileSDK(isPresented:makeSDK:)` | SwiftUI Sumsub-style entry |
| `VerificationInput` / `CredentialsConfig` / `CustomerConfig` | Native inputs |
| `VerificationResult` / `VerificationDecision` | Native result |
| `WIDTHCredentials` / `WIDTHApplicant` | Sumsub-style inputs |
| `WIDTHStatus` / `WIDTHException` / `WIDTHSDKEvent` / `WIDTHDayNightMode` | Sumsub-style status / error / event / theme |
| `ThemeConfig` / `ThemeMode` | Optional theme override |
| `SdkEventLogger` / `SdkLogLevel` | Optional event log callback |
| `WIDTHSDKError` | Error codes |

## Upgrading

Bump the version constraint (SPM `from:` / Podfile) and resolve.

## Notes

- iOS only (no macOS / Mac Catalyst).

## Support

For integration questions, contact long@width.com.

---

© 2014 - 2026 WIDTH Pte. Ltd. All rights reserved. Proprietary and confidential.
