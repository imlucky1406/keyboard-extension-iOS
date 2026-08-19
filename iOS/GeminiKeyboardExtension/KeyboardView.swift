//
//  KeyboardView.swift
//  GeminiKeyboardExtension
//
//  Created by Antigravity on 8/6/26.
//

import SwiftUI

enum KeyboardLayoutMode {
    case alphabetic(capitalized: Bool)
    case numeric
    case symbolic
}

struct KeyboardView: View {
    // Actions bound to KeyboardViewController system proxies
    let insertTextAction: (String) -> Void
    let deleteBackwardAction: () -> Void
    let dismissKeyboardAction: () -> Void
    let advanceToNextKeyboardAction: () -> Void
    let requestContextAction: () -> String
    let replaceContextAction: (String) -> Void
    let openSettingsAction: () -> Void
    
    // UI Layout states
    @State private var layoutMode: KeyboardLayoutMode = .alphabetic(capitalized: true)
    @State private var isProcessingAI: Bool = false
    @State private var statusToastText: String? = nil
    @State private var showSuccessBadge: Bool = false
    
    @Environment(\.colorScheme) var colorScheme
    
    // Core Layout Arrays
    private let row1 = ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"]
    private let row2 = ["a", "s", "d", "f", "g", "h", "j", "k", "l"]
    private let row3 = ["z", "x", "c", "v", "b", "n", "m"]
    
    private let numRow1 = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]
    private let numRow2 = ["-", "/", ":", ";", "(", ")", "$", "&", "@", "\""]
    private let numRow3 = [".", ",", "?", "!", "'", "_", "\\", "~"]
    
    var body: some View {
        VStack(spacing: 8) {
            // 1. AI TOOLBAR & TOAST ACTIONS PANEL
            HStack(spacing: 8) {
                if isProcessingAI {
                    HStack(spacing: 8) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                        Text("Gemini writing...")
                            .font(.system(.footnote, design: .rounded))
                            .foregroundColor(.blue)
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                } else if let toast = statusToastText {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text(toast)
                            .font(.system(.caption, design: .rounded))
                            .lineLimit(1)
                            .foregroundColor(.primary)
                        Spacer()
                        Button(action: { statusToastText = nil }) {
                            Image(systemName: "xmark")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    .padding(.horizontal, 12)
                    .transition(.move(edge: .top))
                } else if showSuccessBadge {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Revised successfully!")
                            .font(.system(.footnote, design: .rounded))
                            .bold()
                            .foregroundColor(.green)
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                } else {
                    // Scrollable presets toolbar
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(WritingStyle.allCases) { style in
                                Button(action: {
                                    triggerAIImprovement(for: style)
                                }) {
                                    HStack(spacing: 5) {
                                        Image(systemName: style.iconName)
                                            .font(.footnote)
                                        Text(style.rawValue)
                                            .font(.system(.footnote, design: .rounded))
                                            .bold()
                                    }
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .background(Color.blue.opacity(0.12))
                                    .foregroundColor(.blue)
                                    .cornerRadius(18)
                                }
                            }
                            
                            // App Settings shortcut button
                            Button(action: {
                                playTapHaptic()
                                openSettingsAction()
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "gearshape.fill")
                                        .font(.footnote)
                                    Text("Settings")
                                        .font(.system(.footnote, design: .rounded))
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(Color.secondary.opacity(0.12))
                                .foregroundColor(.primary)
                                .cornerRadius(18)
                            }
                        }
                        .padding(.horizontal, 12)
                    }
                }
            }
            .frame(height: 38)
            .padding(.top, 4)
            
            // 2. QWERTY CHARACTER PANEL
            VStack(spacing: 6) {
                switch layoutMode {
                case .alphabetic(let capitalized):
                    buildAlphabeticRows(capitalized: capitalized)
                case .numeric:
                    buildNumericRows()
                case .symbolic:
                    buildSymbolicRows()
                }
                
                // SPACE / NAVIGATION BOTTOM ROW (SHARED)
                HStack(spacing: 6) {
                    // Layout switcher button (123 / ABC)
                    Button(action: toggleLayoutMode) {
                        Text(layoutModeSwitchTitle)
                            .font(.system(.subheadline, design: .rounded))
                            .frame(width: 48, height: 42)
                            .background(keyBackgroundColor(isActionKey: true))
                            .cornerRadius(5)
                            .foregroundColor(.primary)
                    }
                    
                    // Globe next input method key
                    Button(action: {
                        playTapHaptic()
                        advanceToNextKeyboardAction()
                    }) {
                        Image(systemName: "globe")
                            .font(.system(size: 18))
                            .frame(width: 42, height: 42)
                            .background(keyBackgroundColor(isActionKey: true))
                            .cornerRadius(5)
                            .foregroundColor(.primary)
                    }
                    
                    // Space Bar
                    Button(action: {
                        playTapHaptic()
                        insertTextAction(" ")
                    }) {
                        Text("space")
                            .font(.system(.body, design: .rounded))
                            .frame(maxWidth: .infinity, minHeight: 42, maxHeight: 42)
                            .background(keyBackgroundColor(isActionKey: false))
                            .cornerRadius(5)
                            .foregroundColor(.primary)
                            .shadow(color: Color.black.opacity(colorScheme == .light ? 0.15 : 0), radius: 1, x: 0, y: 1)
                    }
                    
                    // Return button
                    Button(action: {
                        playTapHaptic()
                        insertTextAction("\n")
                    }) {
                        Text("return")
                            .font(.system(.subheadline, design: .rounded))
                            .frame(width: 72, height: 42)
                            .background(Color.blue)
                            .cornerRadius(5)
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 3)
            }
            .padding(.bottom, 6)
        }
        .background(keyboardBackdropColor())
    }
    
    // MARK: - Sub-layouts
    @ViewBuilder
    private func buildAlphabeticRows(capitalized: Bool) -> some View {
        // ROW 1
        HStack(spacing: 5) {
            ForEach(row1, id: \.self) { key in
                buildGeneralKey(capitalized ? key.uppercased() : key)
            }
        }
        .padding(.horizontal, 3)
        
        // ROW 2
        HStack(spacing: 5) {
            Spacer()
                .frame(width: 8)
            ForEach(row2, id: \.self) { key in
                buildGeneralKey(capitalized ? key.uppercased() : key)
            }
            Spacer()
                .frame(width: 8)
        }
        .padding(.horizontal, 3)
        
        // ROW 3: Shift - Chars - Backspace
        HStack(spacing: 5) {
            // Shift / Caps Button
            Button(action: toggleShift) {
                Image(systemName: capitalized ? "shift.fill" : "shift")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(maxWidth: .infinity, minHeight: 42, maxHeight: 42)
                    .background(keyBackgroundColor(isActionKey: true))
                    .cornerRadius(5)
                    .foregroundColor(capitalized ? .blue : .primary)
            }
            
            ForEach(row3, id: \.self) { key in
                buildGeneralKey(capitalized ? key.uppercased() : key)
            }
            
            // Delete Key
            Button(action: {
                deleteBackwardAction()
            }) {
                Image(systemName: "delete.left")
                    .font(.system(size: 16))
                    .frame(maxWidth: .infinity, minHeight: 42, maxHeight: 42)
                    .background(keyBackgroundColor(isActionKey: true))
                    .cornerRadius(5)
                    .foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 3)
    }
    
    @ViewBuilder
    private func buildNumericRows() -> some View {
        HStack(spacing: 5) {
            ForEach(numRow1, id: \.self) { key in
                buildGeneralKey(key)
            }
        }
        .padding(.horizontal, 3)
        
        HStack(spacing: 5) {
            ForEach(numRow2, id: \.self) { key in
                buildGeneralKey(key)
            }
        }
        .padding(.horizontal, 3)
        
        HStack(spacing: 5) {
            Button(action: {
                playTapHaptic()
                layoutMode = .symbolic
            }) {
                Text("#+=")
                    .font(.system(.subheadline, design: .rounded))
                    .frame(maxWidth: .infinity, minHeight: 42, maxHeight: 42)
                    .background(keyBackgroundColor(isActionKey: true))
                    .cornerRadius(5)
                    .foregroundColor(.primary)
            }
            
            ForEach(numRow3, id: \.self) { key in
                buildGeneralKey(key)
            }
            
            Button(action: {
                deleteBackwardAction()
            }) {
                Image(systemName: "delete.left")
                    .font(.system(size: 16))
                    .frame(maxWidth: .infinity, minHeight: 42, maxHeight: 42)
                    .background(keyBackgroundColor(isActionKey: true))
                    .cornerRadius(5)
                    .foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 3)
    }
    
    @ViewBuilder
    private func buildSymbolicRows() -> some View {
        HStack(spacing: 5) {
            ForEach(["[", "]", "{", "}", "#", "%", "^", "*", "+", "="], id: \.self) { key in
                buildGeneralKey(key)
            }
        }
        .padding(.horizontal, 3)
        
        HStack(spacing: 5) {
            ForEach(["_", "\\", "|", "~", "<", ">", "€", "£", "¥", "•"], id: \.self) { key in
                buildGeneralKey(key)
            }
        }
        .padding(.horizontal, 3)
        
        HStack(spacing: 5) {
            Button(action: {
                playTapHaptic()
                layoutMode = .numeric
            }) {
                Text("123")
                    .font(.system(.subheadline, design: .rounded))
                    .frame(maxWidth: .infinity, minHeight: 42, maxHeight: 42)
                    .background(keyBackgroundColor(isActionKey: true))
                    .cornerRadius(5)
                    .foregroundColor(.primary)
            }
            
            ForEach([".", ",", "?", "!", "'", "\"", ";", "`"], id: \.self) { key in
                buildGeneralKey(key)
            }
            
            Button(action: {
                deleteBackwardAction()
            }) {
                Image(systemName: "delete.left")
                    .font(.system(size: 16))
                    .frame(maxWidth: .infinity, minHeight: 42, maxHeight: 42)
                    .background(keyBackgroundColor(isActionKey: true))
                    .cornerRadius(5)
                    .foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 3)
    }
    
    @ViewBuilder
    private func buildGeneralKey(_ key: String) -> some View {
        Button(action: {
            playTapHaptic()
            insertTextAction(key)
            // Auto down-shift keyboard after typing a cap
            if case .alphabetic(let capitalized) = layoutMode, capitalized {
                layoutMode = .alphabetic(capitalized: false)
            }
        }) {
            Text(key)
                .font(.system(size: 20, weight: .regular, design: .rounded))
                .frame(maxWidth: .infinity, minHeight: 42, maxHeight: 42)
                .background(keyBackgroundColor(isActionKey: false))
                .cornerRadius(5)
                .foregroundColor(.primary)
                .shadow(color: Color.black.opacity(colorScheme == .light ? 0.15 : 0), radius: 1, x: 0, y: 1)
        }
    }
    
    // MARK: - AI Action Logic
    private func triggerAIImprovement(for style: WritingStyle) {
        playActionHaptic()
        
        let textContext = requestContextAction().trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !textContext.isEmpty else {
            showToast(message: "Write some text first before clicking \(style.rawValue)!")
            return
        }
        
        statusToastText = nil
        isProcessingAI = true
        
        GeminiService.shared.improveText(text: textContext, style: style) { result in
            DispatchQueue.main.async {
                self.isProcessingAI = false
                switch result {
                case .success(let improvedText):
                    self.showSuccessBadge = true
                    self.replaceContextAction(improvedText)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                        self.showSuccessBadge = false
                    }
                case .failure(let error):
                    self.showToast(message: error.errorDescription ?? "Request failed.")
                }
            }
        }
    }
    
    // MARK: - Helpers
    private func showToast(message: String) {
        self.statusToastText = message
        // Auto remove toast after 5s
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            if self.statusToastText == message {
                self.statusToastText = nil
            }
        }
    }
    
    private var layoutModeSwitchTitle: String {
        switch layoutMode {
        case .alphabetic:
            return "123"
        case .numeric, .symbolic:
            return "ABC"
        }
    }
    
    private func toggleLayoutMode() {
        playTapHaptic()
        switch layoutMode {
        case .alphabetic:
            layoutMode = .numeric
        case .numeric, .symbolic:
            layoutMode = .alphabetic(capitalized: true)
        }
    }
    
    private func toggleShift() {
        playTapHaptic()
        if case .alphabetic(let capitalized) = layoutMode {
            layoutMode = .alphabetic(capitalized: !capitalized)
        }
    }
    
    private func playTapHaptic() {
        // Selection haptic (low impact, perfect for standard letters typings)
        let feedback = UISelectionFeedbackGenerator()
        feedback.selectionChanged()
    }
    
    private func playActionHaptic() {
        let feedback = UIImpactFeedbackGenerator(style: .medium)
        feedback.impactOccurred()
    }
    
    // Theme Styling configurations
    private func keyboardBackdropColor() -> Color {
        // Native standard keyboard background gray
        return colorScheme == .dark
            ? Color(red: 46/255, green: 46/255, blue: 46/255)
            : Color(red: 209/255, green: 211/255, blue: 217/255)
    }
    
    private func keyBackgroundColor(isActionKey: Bool) -> Color {
        if colorScheme == .dark {
            return isActionKey
                ? Color(red: 68/255, green: 68/255, blue: 68/255) // Dark Gray for actions
                : Color(red: 90/255, green: 90/255, blue: 90/255) // Lighter Gray for chars
        } else {
            return isActionKey
                ? Color(red: 172/255, green: 176/255, blue: 185/255) // System Gray
                : Color.white
        }
    }
}
