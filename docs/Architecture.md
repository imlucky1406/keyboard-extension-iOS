# Project Architecture: Gemini Text Improver Extension 🚀

The **Gemini Text Improver** is a context-aware Chrome writing assistant designed to operate with zero background network overhead, initiating Google Gemini API requests only when explicitly requested by the user.

---

## 🛠 System Overview

The extension is modularized into three main execution boundaries:
1. **Injected Content Script (`content.js`)**: Interacts directly with the page DOM, rendering the floating capsule widget inside text inputs.
2. **Background Worker (`background.js`)**: Manages the credentials, executes direct calls to the Google Gemini API (`v1beta`), handles transient network errors (with exponential backoff retries), and runs a custom client-side JSON repair algorithm.
3. **Popup Options UI (`popup.html` / `popup.js`)**: Handles user configuration (API key management, model choice, active settings) using Chrome's client storage.

### Data Flow Diagram

```mermaid
graph TD
    UserSelection["User Text Input/Selection"] -->|"Triggers Content Script"| ContentScript["Content Script (Shadow DOM)"]
    ContentScript -->|"Sends chrome.runtime Message"| BackgroundWorker["Background Service Worker"]
    
    subgraph Background Boundary
        BackgroundWorker -->|"Loads API Key & Model"| StorageReader["Storage API"]
        BackgroundWorker -->|"Performs Fetch"| EndpointSelector{"API Interface"}
        EndpointSelector -->|"Grammar Check (Structured JSON)"| GeminiGrammarAPI["Gemini API (JSON Mode)"]
        EndpointSelector -->|"Rewrite preset / Custom Draft"| GeminiTextAPI["Gemini API (Text Mode)"]
        
        GeminiGrammarAPI -->|"Truncated Response"| JSONRepair["JSON Repair Utility"]
        JSONRepair -->|"Normalized Action Array"| BackgroundWorker
        GeminiTextAPI -->|"Raw Output"| BackgroundWorker
    end
    
    BackgroundWorker -->|"Delivers Clean Result"| ContentScript
    ContentScript -->|"Inserts / Replaces Code"| DomUpdate["DOM Node Range Injected"]
```

---

## 🔍 Core Component breakdown

### 1. Injected Content Script (`content.js`)
* **Shadow DOM Isolation**: The user interface is injected inside an isolated Shadow DOM (`#gemini-improver-root`) to completely prevent conflicts with parent website styling (e.g. on Gmail, Slack, or WhatsApp Web).
* **Selection Caching**: Before triggering any floating popup menu or calling the background script, the content script caches the user's cursor range (`savedSelectionRange`) and node positions. This prevents browser focus loss when the user clicks inside the assistant UI.
* **Auto/Manual Grammar Checks**: Monitors keypresses inside fields to display inline proofread suggestions, applying a debounce interval of two seconds after typing pauses.

### 2. Background Service Worker (`background.js`)
* **API Query Routing**: Handles `IMPROVE_TEXT`, `CHECK_GRAMMAR`, and `GENERATE_TEXT` calls using modern Google API endpoints:
  - Default: `gemini-3.5-flash-lite` (supports lightning-fast text generations).
  - Production configurations also support `gemini-3.6-flash` and `gemini-3.1-pro-preview`.
* **Transient Error Protection**: Configured with automatic retries for standard rate limiting codes (`HTTP 429`) or server overloads (`HTTP 503/504`).
* **JSON Repair System**: If a response is truncated mid-stream by Google's API due to size constraints or rate-limiting cuts, local state parsing applies brace recovery to make the response consumable:
  ```javascript
  // Closes open strings, brackets, and braces in reverse order to balance the structure
  while (stack.length > 0) {
    const last = stack.pop();
    if (last === '{') repaired += '}';
    else if (last === '[') repaired += ']';
  }
  ```

### 3. Settings Control Center (`popup.js`)
* Persists parameters in `chrome.storage.local`.
* Includes an endpoint checker to test the validity of the entered API key against the Gemini API in real-time.

---

## 🔒 Security & Privacy Guideline

> [!IMPORTANT]
> Your Gemini API key is processed exclusively inside Chrome's private local storage space.
> * **Zero Remote Middlemen**: Requests route directly from the client browser to the Google Generative Language API.
> * **No Server Telemetry**: There is no analytics service or database compiling your drafted text.
