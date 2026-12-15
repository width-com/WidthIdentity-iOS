# WIDTH Identity Verification iOS SDK

Version: `1.0.17`

A drop-in SDK for WIDTH identity verification (KYC / KYB). Add one package and
call one entry point; the SDK presents the whole flow full-screen and returns one
result.

## Requirements

- iOS 16.0+ deployment target (iOS only — no macOS / Mac Catalyst)
- Xcode 16+, Swift 5.9+
- Swift Package Manager or CocoaPods
- No other dependencies or linker flags to add — everything ships in the package

## Installation

### Swift Package Manager

In Xcode, *File → Add Package Dependencies…* and enter
`https://github.com/width-com/WidthIdentity-iOS.git`, or in your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/width-com/WidthIdentity-iOS.git", from: "1.0.17"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "WidthIdentity", package: "WidthIdentity-iOS"),
    ]),
]
```

### CocoaPods

`WidthIdentity` is published to WIDTH's Specs repo, so add it as a source in your
`Podfile`:

```ruby
source 'https://github.com/width-com/Specs.git'
source 'https://cdn.cocoapods.org/'

target 'YourApp' do
  pod 'WidthIdentity', '~> 1.0.17'
end
```

Then run `pod install`.


## Permissions

Add to your app's `Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Used to capture identity documents and complete the liveness check.</string>

<key>NSMicrophoneUsageDescription</key>
<string>Used to record background audio during document verification to help prevent fraud.</string>

<key>NSSpeechRecognitionUsageDescription</key>
<string>This app does not request speech recognition.</string>
```

- Camera and microphone are required: without them the app crashes when the
  document scan opens. The SDK asks for them itself when needed.
- Speech recognition is never requested, but the App Store rejects the upload
  without the key (ITMS-90683).
- No photo library key is needed — images are picked with the system photo picker.
- No App Transport Security exceptions are needed.

## Launch

```swift
import UIKit
import WidthIdentity

final class ViewController: UIViewController {
    func startVerification() throws {
        let input = try VerificationInput(
            credentials: CredentialsConfig(domain: "YOUR_DOMAIN", sdkToken: "YOUR_SDK_TOKEN"),
            customer: CustomerConfig(customerId: "user-123")
        )

        WIDTHVerification.present(from: self, input: input) { result in
            switch result {
            case .completed(let executionId, let decision):        // .approved / .rejected / .review
                print("completed:", executionId, decision)
            case .dismissed(let executionId):                      // closed; the next launch resumes it
                print("dismissed:", executionId ?? "-")
            case .cancelled(let executionId):                      // discarded by the user
                print("cancelled:", executionId)
            case .failed(let code, let message, let executionId):
                print("failed:", code, message, executionId ?? "-")
            case .waiting(let executionId):                        // not delivered at present
                print("waiting:", executionId)
            }
        }
    }
}
```

Your server gets `sdkToken` and your domains from WIDTH with your API credentials: pass
`sdkToken` as issued, and as `domain` the `id` of the domain to verify in (usually the
one with code `DEFAULT`).

In SwiftUI, use the modifier — the `input` closure runs when the flow opens:

```swift
Button("Verify") { presenting = true }
    .widthVerification(isPresented: $presenting, input: {
        try VerificationInput(
            credentials: CredentialsConfig(domain: "YOUR_DOMAIN", sdkToken: "YOUR_SDK_TOKEN"),
            customer: CustomerConfig(customerId: customerId)
        )
    }) { result in
        // same VerificationResult as above
    }
```

- `customerId` (your user's ID) is the only required field.
  The next launch for the same customer resumes their unfinished verification.
- Invalid input throws `WIDTHSDKError.invalidInput` when `VerificationInput` is
  built; from the SwiftUI `input` closure it arrives as `.failed(code: "W-INIT-101", …)`.

### Optional parameters

| Parameter | Default | Use |
|---|---|---|
| `eventType` | the user picks | `"KYC_EVENT"` / `"KYB_EVENT"` start that flow directly; `"CUSTOM_EVENT"` needs `workflowId` |
| `workflowId` | — | Start one specific published workflow (below) |
| `language` | `.en` | `.en` / `.zh`; the device language is not followed |
| `theme` | `ThemeConfig(themeMode: .system)` | `.system` / `.light` / `.dark` |
| `customFields` | — | Values for the **Custom Fields** of the workflow's Flow Event node (below) |
| `eventFields` | — | Values for the **Fields** declared on the event, and the customer's `email` / `phone` (below) |
| `shareToken` | — | A Reusable KYC share token received from a partner (below) |
| `eventLogger` | — | Receives SDK events ([Event logging](#event-logging-optional)) |

Length limits: `customerId` 128 characters, `workflowId` 64 (no spaces), `shareToken`
256; in `eventFields`, `email` 254 and `phone` 64.

**`customFields` / `eventFields`**

```swift
customFields: ["amount": "50000", "currency": "USDT"],
eventFields: ["email": "user@example.com", "phone": "+6581234567", "riskLevel": "HIGH"],
```

- The customer's email and phone, if you have them, go in `eventFields` as `email`
  / `phone` (strings). Both are optional. Each `customerId` is bound to the first
  email it is launched with, and an email to one `customerId`; a launch that breaks
  this fails with `W-INIT-411`.
- Values: strings, numbers, booleans, `nil`, arrays and dictionaries — at most
  16,384 characters as JSON. Send money and other exact decimals as strings. For
  a value in a variable, write `.string(x)`, `.int(x)`, `.bool(x)`, `.double(x)`
  or `.decimal(x)`.
- `customFields` keys: letters, digits and `_`, not starting with a digit. Keys
  not declared on the Flow Event node are ignored.
- `eventFields` keys: the field names declared on the event (`applicant.type` is a
  nested dictionary). A missing required field or a value of the wrong type makes
  the launch fail. Don't use `requestNo`, `schedulerTaskId`, `sourceWorkflowInstanceId`,
  `globalContext`, `headers`, `tenantId`, `domainId`, `source`, `customerType` or
  `userId`.
- Both are sent only when a new verification starts; a resumed one keeps its
  original values. They come from the device, so values your risk rules must trust
  should come from your server.

**`workflowId`** — for an event with several published workflows, e.g. a custom
event with basic and advanced levels. Get the id with `workflow.custom.list` from
your server, and pass `eventType` with it (`"CUSTOM_EVENT"` for a custom event).
The event is available on iOS only while the workflow created most recently under
it is published with iOS ticked; otherwise the launch fails with `W-INIT-413`.

**`shareToken`** — if a partner shared a customer's verified profile with you,
pass the token you received. When the workflow has a Reusable Identity / Reusable
Width ID step, the SDK asks the customer whether to reuse it.

### Handler-style entry (alternative)

```swift
let sdk = WIDTHMobileSDK(accessToken: "YOUR_SDK_TOKEN")
sdk.credentials = .init(domain: "YOUR_DOMAIN")
sdk.applicant   = .init(customerId: "user-123")
sdk.verificationHandler { isApproved in /* final decision */ }
sdk.onStatusDidChange { sdk, status in
    if let fail = sdk.failReason { print("failed:", fail.code, fail.message) }
}
sdk.present(from: self)
```

In SwiftUI, build and return the `sdk` inside `.widthMobileSDK(isPresented: $presenting) { … }`.

Same flow and options: `eventType`, `workflowId`, `language`, `dayNightMode`,
`customFields`, `eventFields`, `shareToken`, plus `onEvent` / `onDidDismiss`.
`sdk.status` is `.approved`, `.finallyRejected`, `.pending` (manual review),
`.incomplete` (closed, resumable), `.cancelled` (discarded) or `.failed`
(`sdk.failReason` has `code` / `message`; invalid input also ends here).

## Results

| Result | Meaning |
|---|---|
| `.completed(executionId, decision)` | The workflow reached a decision: `.approved`, `.rejected` or `.review` (manual review) |
| `.dismissed(executionId?)` | The user closed the SDK and kept their progress; the next launch for the same customer resumes it. `executionId` is `nil` if nothing had started |
| `.cancelled(executionId)` | The user discarded the verification; it can't be resumed |
| `.failed(code, message, executionId?)` | The verification could not finish |
| `.waiting(executionId)` | Reserved; not delivered at present |

`.failed` codes to know:

- `W-WF-104` / `W-WF-105` / `W-WF-106` — the server ended the verification (a step
  failed, it timed out, or it was cancelled elsewhere). Look up the `executionId`
  on the platform; the next launch starts a new verification. Not a rejection of
  the user.
- `W-WF-201` — the workflow reached a step this SDK version can't show; `message`
  names it. The verification stays open, so the next launch shows the same error
  until the workflow is changed or the SDK upgraded; cancel verifications already
  stuck there on the server side. Pop-up Message steps need SDK 1.0.16 or later.
- `W-RISK-102` — the SDK could not connect in time. If the network is fine, the
  `sdkToken` is usually from another environment: use your production credentials.

## Event logging (optional)

```swift
final class MyLogger: SdkEventLogger {
    func onEvent(level: SdkLogLevel, tag: String, message: String, error: Error?) {
        // forward to your logging backend
    }
}

let input = try VerificationInput(credentials: ..., customer: ..., eventLogger: MyLogger())
```

Known personal data is removed before the callback. The handler-style entry gets
the same events through `sdk.onEvent`.

## Public API

Everything public is in the `WidthIdentity` module.

| Symbol | Purpose |
|---|---|
| `WIDTHVerification`, `View.widthVerification`, `VerificationInput`, `CredentialsConfig`, `CustomerConfig`, `CustomFieldValue`, `ThemeConfig`, `UILanguage` | Launch |
| `VerificationResult`, `VerificationDecision`, `WIDTHSDKError` | Result |
| `WIDTHMobileSDK`, `View.widthMobileSDK`, `WIDTHCredentials`, `WIDTHApplicant`, `WIDTHStatus`, `WIDTHException`, `WIDTHSDKEvent`, `WIDTHDayNightMode` | Handler-style entry |
| `SdkEventLogger`, `SdkLogLevel` | Event logging |

## Upgrading

Bump the version in your SPM `from:` or Podfile line, then resolve packages /
run `pod install`.

**1.0.17:** `CustomerConfig` and `WIDTHApplicant` no longer take `email`. If you
have it, pass it in `eventFields` as `"email"` (and a phone number as `"phone"`).


## Support

For integration questions, contact long@width.com.

---

© 2014 - 2026 WIDTH Pte. Ltd. All rights reserved. Proprietary and confidential.
