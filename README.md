# WIDTH Identity Verification iOS SDK

Version: `1.0.2`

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
    .package(url: "https://github.com/width-com/WidthIdentity-iOS.git", from: "1.0.2"),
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
  pod 'WidthIdentity', '~> 1.0.2'
end
```

Then `pod install`.

## Info.plist permissions

```xml
<!-- Required: document capture and liveness -->
<key>NSCameraUsageDescription</key>
<string>Used to capture identity documents and complete the liveness check.</string>

<!-- Optional: only if you let users pick a document image from the photo
     library. The SDK uses the system PhotosPicker, which does not strictly
     require this key. -->
<key>NSPhotoLibraryUsageDescription</key>
<string>Used to select identity document images.</string>
```

Camera is the only mandatory key. The SDK does **not** use the microphone
(liveness audio is playback-only), and there is no SDK environment Info.plist key.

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

        WidthVerification.present(from: self, input: input) { result in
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

### Builder style (alternative)

A fluent builder assembles the same input and delivers a single result through
`onCompleted`.

```swift
import WidthIdentity

let sdk = try WidthMobileSDK.Builder()
    .withAccessToken("YOUR_SDK_TOKEN")
    .withCredentials(appId: "YOUR_APP_ID", apiKey: "YOUR_API_KEY", domain: "YOUR_DOMAIN")
    .withApplicant(customerId: "user-123", email: "user@example.com")
    .withForcedDayNightMode(.night)        // optional; omit to follow the system
    .withEventLogger(MyLogger())           // optional; see Event Logging
    .onCompleted { result in
        switch result {
        case .successTermination(let status, let executionId):   // see status table
            print("done:", status, executionId ?? "(no execution)")
        case .abnormalTermination(let exception, _):
            print("failed:", exception.code, exception.message)
        }
    }
    .build()

sdk.present(from: self)
```

SwiftUI:

```swift
Button("Verify") { presenting = true }
    .widthMobileSDK(isPresented: $presenting) { builder in
        try builder
            .withAccessToken("YOUR_SDK_TOKEN")
            .withCredentials(appId: "YOUR_APP_ID", apiKey: "YOUR_API_KEY", domain: "YOUR_DOMAIN")
            .withApplicant(customerId: customerId, email: email)
            .onCompleted { result in /* WidthCompletionResult */ }
            .build()
    }
```

`build()` throws `WidthSDKError.invalidInput` under the same conditions as
`VerificationInput.init` (empty token, credentials, customerId, or email).

## Event logging (optional)

Pass an `SdkEventLogger` to receive SDK lifecycle events (INFO / WARN / ERROR)
in your own pipeline (Crashlytics, DataDog, etc.). Known PII is redacted before
the callback fires.

```swift
final class MyLogger: SdkEventLogger {
    func onEvent(level: SdkLogLevel, tag: String, message: String, error: Error?) {
        // forward to your logging backend
    }
}

// Direct input:
let input = try VerificationInput(credentials: ..., customer: ..., eventLogger: MyLogger())
// Builder: .withEventLogger(MyLogger())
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

### Builder `WidthCompletionResult`

| Case | When |
|---|---|
| `.successTermination(status, executionId?)` | Flow ended normally; final state carried by `status` |
| `.abnormalTermination(exception, executionId?)` | Technical failure; `exception.code` / `exception.message` carry detail |

`status` is a `WidthStatus`: `.approved`, `.finallyRejected`, `.pending`
(manual review), `.incomplete` (resumable), `.cancelled` (destroyed).
`exception` is a `WidthException`: one of `.initialization`, `.network`, `.api`,
`.permission`, `.workflow`, `.unknown` — each exposing `code` and `message`.

## Public API

| Symbol | Purpose |
|---|---|
| `WidthVerification.present(from:input:completion:)` | UIKit entry point |
| `View.widthVerification(isPresented:input:onResult:)` | SwiftUI entry point |
| `WidthMobileSDK.Builder` + `present(from:)` | UIKit builder-style entry |
| `View.widthMobileSDK(isPresented:build:)` | SwiftUI builder-style entry |
| `VerificationInput` / `CredentialsConfig` / `CustomerConfig` | Inputs |
| `VerificationResult` / `VerificationDecision` | Direct-input result |
| `WidthCompletionResult` / `WidthStatus` / `WidthException` | Builder result types |
| `ThemeConfig` / `ThemeMode` / `WidthDayNightMode` | Optional theme / day-night override |
| `SdkEventLogger` / `SdkLogLevel` | Optional event log callback |
| `WidthSDKError` | Error codes |

## Upgrading

Bump the version constraint (SPM `from:` / Podfile) and resolve.

## Notes

- iOS only (no macOS / Mac Catalyst).

## Support

For integration questions, contact long@width.com.

---

© 2014 - 2026 WIDTH Pte. Ltd. All rights reserved. Proprietary and confidential.
