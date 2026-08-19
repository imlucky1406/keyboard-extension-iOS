//
//  GeminiService.swift
//  GeminiKeyboard
//
//  Created by Antigravity on 8/6/26.
//

import Foundation

public enum GeminiError: LocalizedError {
    case missingApiKey
    case invalidResponse
    case requestTimedOut
    case apiError(statusCode: Int, message: String)
    case maxRetriesExceeded
    case networkError(Error)
    
    public var errorDescription: String? {
        switch self {
        case .missingApiKey:
            return "Missing Gemini API Key. Please configure it in the main App settings first."
        case .invalidResponse:
            return "Invalid response format received from Gemini API."
        case .requestTimedOut:
            return "Connection to Gemini timed out. Please check your internet connection and try again."
        case .apiError(let code, let msg):
            return "Gemini API Error (HTTP \(code)): \(msg)"
        case .maxRetriesExceeded:
            return "Multiple collection failures. Rate limit reached, or Google servers are currently busy."
        case .networkError(let baseErr):
            return baseErr.localizedDescription
        }
    }
}

public class GeminiService {
    public static let shared = GeminiService()
    
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta"
    private let timeoutInterval: TimeInterval = 15.0
    private let maxRetries = 2
    
    private init() {}
    
    /// Requests Gemini to improve or modify the input text based on the style prompt.
    /// - Parameters:
    ///   - text: Raw text to process.
    ///   - style: The desired writing preset.
    ///   - completion: Completion handler returning Result with text or Error.
    public func improveText(text: String, style: WritingStyle, completion: @escaping (Result<String, GeminiError>) -> Void) {
        let apiKey = AppGroupManager.shared.apiKey
        let model = AppGroupManager.shared.selectedModel
        
        guard !apiKey.isEmpty else {
            completion(.failure(.missingApiKey))
            return
        }
        
        let prompt = PromptBuilder.build(for: style, text: text)
        executeRequest(prompt: prompt, model: model, apiKey: apiKey, retryCount: 0, completion: completion)
    }
    
    private func executeRequest(prompt: String, model: String, apiKey: String, retryCount: Int, completion: @escaping (Result<String, GeminiError>) -> Void) {
        let endpoint = "\(baseURL)/models/\(model):generateContent?key=\(apiKey)"
        
        guard let url = URL(string: endpoint) else {
            completion(.failure(.invalidResponse))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = timeoutInterval
        
        // Prepare Request Payload
        let payload: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt]
                    ]
                ]
            ],
            "generationConfig": [
                "maxOutputTokens": 2048,
                "temperature": 0.3
            ]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload, options: [])
        } catch {
            completion(.failure(.invalidResponse))
            return
        }
        
        let task = URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            // Check Network Errors
            if let error = error {
                let nsError = error as NSError
                if nsError.code == NSURLErrorTimedOut {
                    completion(.failure(.requestTimedOut))
                } else {
                    completion(.failure(.networkError(error)))
                }
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(.invalidResponse))
                return
            }
            
            let statusCode = httpResponse.statusCode
            
            // Handle Success Status (200 OK)
            if statusCode == 200 {
                guard let data = data else {
                    completion(.failure(.invalidResponse))
                    return
                }
                
                self.parseGeminiResponse(data: data, completion: completion)
                return
            }
            
            // Handle Rate Limit (429) or Transient Errors (503, 504) with Retry Backoff
            let isTransient = [429, 503, 504].contains(statusCode)
            if isTransient && retryCount < self.maxRetries {
                let delay = Double(retryCount + 1) * 1.5 // 1.5s, 3.0s delay
                DispatchQueue.global().asyncAfter(deadline: .now() + delay) {
                    self.executeRequest(prompt: prompt, model: model, apiKey: apiKey, retryCount: retryCount + 1, completion: completion)
                }
                return
            }
            
            // Parse Error Message
            var errorMessage = "Unknown API Connection Failure."
            if let data = data,
               let errorJSON = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
               let errorDetail = errorJSON["error"] as? [String: Any],
               let message = errorDetail["message"] as? String {
                errorMessage = message
            }
            
            if retryCount >= self.maxRetries {
                completion(.failure(.maxRetriesExceeded))
            } else {
                completion(.failure(.apiError(statusCode: statusCode, message: errorMessage)))
            }
        }
        
        task.resume()
    }
    
    private func parseGeminiResponse(data: Data, completion: (Result<String, GeminiError>) -> Void) {
        do {
            if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
               let candidates = json["candidates"] as? [[String: Any]],
               let firstCandidate = candidates.first,
               let content = firstCandidate["content"] as? [String: Any],
               let parts = content["parts"] as? [[String: Any]],
               let firstPart = parts.first,
               let text = firstPart["text"] as? String {
                
                let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
                completion(.success(cleanedText))
            } else {
                completion(.failure(.invalidResponse))
            }
        } catch {
            completion(.failure(.invalidResponse))
        }
    }
}
