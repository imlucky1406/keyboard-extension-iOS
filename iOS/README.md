# Gemini Custom Keyboard Extension 🚀

A premium native iOS writing assistant application featuring an integrated custom system Keyboard Extension. It allows users to write, restyle, translate, and expand text inside any editable input field in any iOS app (such as WhatsApp, Notes, Slack, Gmail, or Safari) using Google Gemini AI models.

---

## 📂 Folder Structure

The project is structured under the `iOS/` directory of the workspace:

```bash
├── GeminiKeyboard.xcodeproj/         # Xcode Project files
│   ├── project.pbxproj               # Build targets, linking, compile config
│   └── project.xcworkspace/          # Workspace files configurations
│
├── Shared/                           # Cross-target module code
│   ├── AppGroupManager.swift         # App Group shared UserDefaults settings
│   ├── PromptBuilder.swift          # Custom modular AI prompts builder
│   └── GeminiService.swift           # API REST operations (retry, timeouts)
│
├── GeminiKeyboard/                   # Host Configuration Application Target
│   ├── GeminiKeyboardApp.swift       # SwiftUI Entry Point
│   ├── Views/
│   │   └── SettingsView.swift        # Onboarding Guide & Key configurations
│   ├── Assets.xcassets/              # App icon sets and graphic content
│   ├── Info.plist                    # App capabilities and URL Schemes
│   └── GeminiKeyboard.entitlements   # Shared Sandbox App Group details
│
└── GeminiKeyboardExtension/          # Custom Keyboard Service target
    ├── KeyboardViewController.swift  # Input ViewController system bridge
    ├── KeyboardView.swift            # SwiftUI visual layout & Keyboard grid
    ├── Assets.xcassets/              # Local icons and configurations
    ├── Info.plist                    # Keyboard service class registration
    └── GeminiKeyboardExtension.entitlements
```

---

## 🛠️ Architecture Specification (MVVM + Clean Architecture)

The system is split into independent clean boundaries:
1. **Presentation Layer (SwiftUI)**:
   - `SettingsView` (Onboarding, verification UI, model options).
   - `KeyboardView` (The QWERTY key grid and the scrolling horizontal AI templates action bar).
2. **Controller/Bridge Layer (UIKit)**:
   - `KeyboardViewController` interacts with the system using `textDocumentProxy` to read active text selections or delete/insert blocks.
3. **Domain/Service Layer (Shared Code)**:
   - `GeminiService` controls REST network transactions.
   - `AppGroupManager` governs state syncs.
   - `PromptBuilder` aggregates prompt instructions.

### Dynamic Interaction Model

```mermaid
sequenceDiagram
    participant User as User Typing
    participant KView as Keyboard View (SwiftUI)
    participant KVC as Keyboard View Controller (UIKit)
    participant Proxy as Text Document Proxy
    participant Gemini as Gemini API
    
    User->>KView: Taps "💼 Professional"
    KView->>KVC: Request active text input context
    KVC->>Proxy: Read selectedText (or text before cursor)
    Proxy-->>KVC: Returns text context
    KVC-->>KView: Delivers text context
    KView->>Gemini: POST generateContent (Prompt + Text)
    Note over Gemini: API Processes Prompt<br/>with chosen model
    Gemini-->>KView: Returns 200 OK (Clean Result string)
    KView->>KVC: Request replace selected context
    KVC->>Proxy: backspace old text length
    KVC->>Proxy: insertText(improvedResult)
    KVC->>User: Play Haptic Confirmation (.success)
```

---

## ⚙️ How App Groups Work

In iOS, a keyboard extension runs in an **isolated sandbox process** separate from the host application. 
To share settings (like the Gemini API Key or preferred model options), both targets must be assigned to a shared **App Group**:
- The project is configured with App Group identifier: `group.com.lucky.GeminiTextImprover`.
- Standard `UserDefaults.standard` does **not** cross process boundaries. Instead, we use `UserDefaults(suiteName: AppGroupManager.groupIdentifier)`.
- When you input and save your credentials in the main app, it writes to this shared sandbox plist. When the custom keyboard loads, it reads from the exact same plist.

---

## 🔌 Gemini API & Request System

`GeminiService.swift` performs direct HTTPS REST requests using `URLSession` to Google's endpoints:
`https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={key}`

### Key Guardrails Built In:
* **Timeout**: Set to `15.0` seconds to cancel hung requests and release the memory.
* **Transient Error Protection**: Retries on error status codes `429` (Rate limit), `503`, and `504` with an incremental delaying backoff (e.g. 1.5s then 3.0s).
* **Zero explanation output bounds**: System instructions force the model to output *only* the modified text. No surrounding quotes or titles are returned.

---

## ⚡ How to Build & Setup

### Prerequisites
* Mac with **Xcode 15+** installed.
* iOS device or simulator running **iOS 17.0+**.
* A valid **Gemini API Key** from [Google AI Studio](https://aistudio.google.com/).

### Building the Project
1. Open the project in Xcode by double-clicking `iOS/GeminiKeyboard.xcodeproj`.
2. Select your signing team in Xcode settings under the **Signing & Capabilities** tab for both `GeminiKeyboard` and `GeminiKeyboardExtension`.
3. Modify the App Group identifier in the `.entitlements` records to match your developer ID (e.g., `group.com.YOUR_DEVELOPER_ID.GeminiTextImprover`) and update `AppGroupManager.groupIdentifier` in `AppGroupManager.swift`.
4. Choose an iPhone Simulator or connected iOS device, and press **Cmd + R** to run!

---

## 📱 How to Enable the Keyboard on iOS

Once built and installed:
1. Open your iPhone's system **Settings** app.
2. Tap **General** -> **Keyboard** -> **Keyboards**.
3. Tap **Add New Keyboard...** and select **Gemini Text Improver** under the Third-Party options.
4. Select the newly added **Gemini Text Improver - GeminiKeyboard** from the keyboards list.
5. Toggle **Allow Full Access** to **On** (This is required to let the keyboard make API calls to Google).
6. Open any text input field (e.g. Messages, WhatsApp, Notes), tap and hold the **Globe icon (🌐)**, and choose **Gemini Text Improver**!

---

## 🔧 Troubleshooting

* **API calls failing / Keyboard unresponsive**:
  - Verify that **Allow Full Access** is toggled on in the system Keyboard Settings. iOS blocks all network request triggers from keyboard extensions unless Full Access is enabled.
* **API Key validation errors**:
  - Run the main App and re-verify your API key. Capitalization matters. Ensure there are no leading or trailing space characters.
* **Xcode building error (App Group matching)**:
  - Check that the bundle identifiers of the App (`com.lucky.GeminiKeyboard`) and the Extension (`com.lucky.GeminiKeyboard.GeminiKeyboardExtension`) are aligned under the same developer portal profile, and they share an identical group tag in their `.entitlements` configurations.
