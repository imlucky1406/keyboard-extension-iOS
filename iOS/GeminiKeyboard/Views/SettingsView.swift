//
//  SettingsView.swift
//  GeminiKeyboard
//
//  Created by Antigravity on 8/6/26.
//

import SwiftUI

struct SettingsView: View {
    @State private var apiKey: String = ""
    @State private var selectedModel: String = "gemini-2.5-flash"
    @State private var defaultStyle: WritingStyle = .improve
    @State private var isShowingApiKey: Bool = false
    
    // Status State
    @State private var statusMessage: String = ""
    @State private var statusColor: Color = .green
    @State private var isTestingConnection: Bool = false
    @State private var showStatusToast: Bool = false
    
    let models = [
        ("Gemini 2.5 Flash (Recommended)", "gemini-2.5-flash"),
        ("Gemini 2.5 Pro (High Reasoning)", "gemini-2.5-pro"),
        ("Gemini 1.5 Flash", "gemini-1.5-flash"),
        ("Gemini 1.5 Pro", "gemini-1.5-pro"),
        ("Gemini 3.5 Flash Lite", "gemini-3.5-flash-lite"),
        ("Gemini 3.6 Flash", "gemini-3.6-flash")
    ]
    
    var body: some View {
        NavigationView {
            ZView {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header Banner
                        VStack(spacing: 8) {
                            Text("✨")
                                .font(.system(size: 64))
                                .shadow(radius: 10)
                                .scaleEffect(isTestingConnection ? 1.2 : 1.0)
                                .animation(.spring(response: 0.4, dampingFraction: 0.5), value: isTestingConnection)
                            
                            Text("Gemini Text Improver")
                                .font(.system(.title, design: .rounded))
                                .bold()
                                .foregroundColor(.primary)
                            
                            Text("AI-Powered Custom Keyboard for iOS")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 20)
                        
                        // Credentials Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("AI CONFIGURATION")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .letterSpacing(1.0)
                                .foregroundColor(.secondary)
                                .padding(.leading, 8)
                            
                            VStack(spacing: 16) {
                                // API Key Field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Gemini API Key")
                                        .font(.subheadline)
                                        .bold()
                                    
                                    HStack {
                                        if isShowingApiKey {
                                            TextField("Paste your key (AIzaSy...)", text: $apiKey)
                                                .autocapitalization(.none)
                                                .disableAutocorrection(true)
                                                .font(.system(.body, design: .monospaced))
                                        } else {
                                            SecureField("Paste your key (AIzaSy...)", text: $apiKey)
                                                .autocapitalization(.none)
                                                .disableAutocorrection(true)
                                                .font(.system(.body, design: .monospaced))
                                        }
                                        
                                        Button(action: { isShowingApiKey.toggle() }) {
                                            Image(systemName: isShowingApiKey ? "eye.slash" : "eye")
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding()
                                    .background(Color(.secondarySystemGroupedBackground))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                                    )
                                }
                                
                                // Model Options
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Preferred Gemini Model")
                                        .font(.subheadline)
                                        .bold()
                                    
                                    Picker("Model", selection: $selectedModel) {
                                        ForEach(models, id: \.1) { name, id in
                                            Text(name).tag(id)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .background(Color(.secondarySystemGroupedBackground))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                                    )
                                }
                                
                                // Default Style Options
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Default Writing Preset")
                                        .font(.subheadline)
                                        .bold()
                                    
                                    Picker("Default Style", selection: $defaultStyle) {
                                        ForEach(WritingStyle.allCases) { style in
                                            HStack {
                                                Image(systemName: style.iconName)
                                                Text(style.rawValue)
                                            }
                                            .tag(style)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .background(Color(.secondarySystemGroupedBackground))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                                    )
                                }
                                
                                // Save Buttons
                                Button(action: saveSettings) {
                                    HStack {
                                        Spacer()
                                        if isTestingConnection {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                                .padding(.trailing, 8)
                                        }
                                        Text(isTestingConnection ? "Saving & Testing API..." : "Save Settings")
                                            .bold()
                                        Spacer()
                                    }
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(
                                        LinearGradient(gradient: Gradient(colors: [Color.blue, Color.purple]), startPoint: .topLeading, endPoint: .bottomTrailing)
                                    )
                                    .cornerRadius(12)
                                    .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                                }
                                .disabled(isTestingConnection)
                            }
                            .padding(16)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(16)
                        }
                        
                        // Setup Guide Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("HOW TO ENABLE THE KEYBOARD")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .letterSpacing(1.0)
                                .foregroundColor(.secondary)
                                .padding(.leading, 8)
                            
                            VStack(alignment: .leading, spacing: 16) {
                                OnboardingStepRow(index: "1", title: "Open Settings", desc: "Go to your iPhone global System Settings app.")
                                OnboardingStepRow(index: "2", title: "Navigate to Keyboards", desc: "Go to General -> Keyboard -> Keyboards.")
                                OnboardingStepRow(index: "3", title: "Add New Keyboard", desc: "Tap 'Add New Keyboard...' and select 'Gemini Text Improver' under Third-Party Keyboards.")
                                OnboardingStepRow(index: "4", title: "Allow Full Access", desc: "Select the added keyboard and toggle 'Allow Full Access' to enable API network requests.")
                            }
                            .padding(20)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(16)
                        }
                        
                        // Dev notes
                        VStack(alignment: .center, spacing: 4) {
                            Text("Powered by Google AI Studio API")
                            Text("App Group Info: \(AppGroupManager.groupIdentifier)")
                                .font(.system(.caption2, design: .monospaced))
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.vertical, 8)
                    }
                    .padding(.horizontal, 16)
                }
            }
            .navigationTitle("Configuration")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear(perform: loadSettings)
            .overlay(
                VStack {
                    if showStatusToast {
                        Spacer()
                        HStack(spacing: 12) {
                            Image(systemName: statusColor == .green ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                .foregroundColor(statusColor)
                            Text(statusMessage)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 20)
                        .background(Color(.systemBackground))
                        .cornerRadius(30)
                        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 5)
                        .padding(.bottom, 32)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(.spring(), value: showStatusToast)
            )
        }
    }
    
    private func loadSettings() {
        self.apiKey = AppGroupManager.shared.apiKey
        self.selectedModel = AppGroupManager.shared.selectedModel
        self.defaultStyle = AppGroupManager.shared.defaultStyle
    }
    
    private func saveSettings() {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            triggerStatus(message: "API Key cannot be blank.", isSuccess: false)
            return
        }
        
        isTestingConnection = true
        
        // Save first so test API can retrieve it
        AppGroupManager.shared.apiKey = apiKey
        AppGroupManager.shared.selectedModel = selectedModel
        AppGroupManager.shared.defaultStyle = defaultStyle
        
        // Call Gemini API structure to test credentials
        GeminiService.shared.improveText(text: "Hello", style: .grammar) { result in
            DispatchQueue.main.async {
                self.isTestingConnection = false
                switch result {
                case .success:
                    self.triggerStatus(message: "Settings saved and verified successfully!", isSuccess: true)
                case .failure(let error):
                    self.triggerStatus(message: "Valid key? Validation failed: \(error.localizedDescription)", isSuccess: false)
                }
            }
        }
    }
    
    private func triggerStatus(message: String, isSuccess: Bool) {
        self.statusMessage = message
        self.statusColor = isSuccess ? .green : .red
        self.showStatusToast = true
        
        // Auto-dismiss toast
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            self.showStatusToast = false
        }
    }
}

// Subview layouts
struct OnboardingStepRow: View {
    let index: String
    let title: String
    let desc: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text(index)
                .font(.subheadline)
                .bold()
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(Circle().fill(Color.blue))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body)
                    .bold()
                Text(desc)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// Z-Stack View Wrapper helper
struct ZView<Content: View>: View {
    let content: () -> Content
    
    var body: some View {
        ZStack {
            content()
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
