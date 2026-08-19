//
//  KeyboardViewController.swift
//  GeminiKeyboardExtension
//
//  Created by Antigravity on 8/6/26.
//

import UIKit
import SwiftUI

class KeyboardViewController: UIInputViewController {
    
    private var hostingController: UIHostingController<KeyboardView>?
    
    override func updateViewConstraints() {
        super.updateViewConstraints()
        // Add custom view constraints here if needed
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupKeyboardView()
    }
    
    private func setupKeyboardView() {
        // Setup SwiftUI View and inject UI actions
        let keyboardView = KeyboardView(
            insertTextAction: { [weak self] text in
                self?.textDocumentProxy.insertText(text)
                self?.playInputHaptic()
            },
            deleteBackwardAction: { [weak self] in
                self?.textDocumentProxy.deleteBackward()
                self?.playInputHaptic()
            },
            dismissKeyboardAction: { [weak self] in
                self?.dismissKeyboard()
            },
            advanceToNextKeyboardAction: { [weak self] in
                self?.advanceToNextInputMode()
            },
            requestContextAction: { [weak self] in
                return self?.getCurrentInputContext() ?? ""
            },
            replaceContextAction: { [weak self] newText in
                self?.replaceCurrentInputContext(with: newText)
            },
            openSettingsAction: { [weak self] in
                self?.openMainSettingsApp()
            }
        )
        
        hostingController = UIHostingController(rootView: keyboardView)
        guard let hostingView = hostingController?.view else { return }
        
        // Match system backdrop coloring context
        hostingView.backgroundColor = .clear
        addChild(hostingController!)
        view.addSubview(hostingView)
        hostingController?.didMove(toParent: self)
        
        hostingView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hostingView.topAnchor.constraint(equalTo: view.topAnchor),
            hostingView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // Play native system click haptics
    private func playInputHaptic() {
        UIDevice.current.playInputClick()
    }
    
    private func getCurrentInputContext() -> String {
        // Option 1: Selected text (iOS 9+)
        if let selected = textDocumentProxy.selectedText, !selected.isEmpty {
            return selected
        }
        
        // Option 2: Preceding editor sentence/block
        return textDocumentProxy.documentContextBeforeInput ?? ""
    }
    
    private func replaceCurrentInputContext(with newText: String) {
        if let selected = textDocumentProxy.selectedText, !selected.isEmpty {
            // Inserting automatically replaces the active selection range in UIKit extensions
            textDocumentProxy.insertText(newText)
        } else {
            // Backspace character-by-character for preceding context length, then insert new string
            let beforeText = textDocumentProxy.documentContextBeforeInput ?? ""
            for _ in 0..<beforeText.count {
                textDocumentProxy.deleteBackward()
            }
            textDocumentProxy.insertText(newText)
        }
        
        // Trigger success notification haptic
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    private func openMainSettingsApp() {
        var responder: UIResponder? = self
        while responder != nil {
            if let application = responder as? UIApplication {
                application.perform(Selector(("openURL:")), with: URL(string: "geminikeyboard://settings"))
                return
            }
            responder = responder?.next
        }
        
        // Fallback open using URL extension context (often restricted in keyboard context, but provided for completeness)
        if let url = URL(string: "geminikeyboard://settings") {
            self.extensionContext?.open(url, completionHandler: nil)
        }
    }
    
    override func textWillChange(_ textInput: UITextInput?) {
        // Handle input state switches if needed
    }
    
    override func textDidChange(_ textInput: UITextInput?) {
        // Match color schemes according to light/dark interface modes of recipient apps
    }
}
