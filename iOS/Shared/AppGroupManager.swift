//
//  AppGroupManager.swift
//  GeminiKeyboard
//
//  Created by Antigravity on 8/6/26.
//

import Foundation

public enum WritingStyle: String, CaseIterable, Identifiable {
    case improve = "Improve"
    case friendly = "Friendly"
    case professional = "Professional"
    case grammar = "Grammar"
    case shorten = "Shorten"
    case expand = "Expand"
    case translate = "Translate"
    
    public var id: String { self.rawValue }
    
    public var iconName: String {
        switch self {
        case .improve: return "sparkles"
        case .friendly: return "face.smiling"
        case .professional: return "briefcase"
        case .grammar: return "book"
        case .shorten: return "scissors"
        case .expand: return "dock.double.and.arrow.up"
        case .translate: return "globe"
        }
    }
}

public class AppGroupManager {
    public static let shared = AppGroupManager()
    
    // Modify this App Group Identifier to match your Apple Developer Portal configuration
    public static let groupIdentifier = "group.com.lucky.GeminiTextImprover"
    
    private let defaults: UserDefaults?
    
    private init() {
        defaults = UserDefaults(suiteName: AppGroupManager.groupIdentifier)
    }
    
    public var apiKey: String {
        get {
            return defaults?.string(forKey: "geminiApiKey") ?? ""
        }
        set {
            defaults?.set(newValue, forKey: "geminiApiKey")
            defaults?.synchronize()
        }
    }
    
    public var selectedModel: String {
        get {
            return defaults?.string(forKey: "geminiModel") ?? "gemini-2.5-flash"
        }
        set {
            defaults?.set(newValue, forKey: "geminiModel")
            defaults?.synchronize()
        }
    }
    
    public var defaultStyle: WritingStyle {
        get {
            if let rawValue = defaults?.string(forKey: "defaultWritingStyle"),
               let style = WritingStyle(rawValue: rawValue) {
                return style
            }
            return .improve
        }
        set {
            defaults?.set(newValue.rawValue, forKey: "defaultWritingStyle")
            defaults?.synchronize()
        }
    }
    
    public var isValidConfiguration: Bool {
        return !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
