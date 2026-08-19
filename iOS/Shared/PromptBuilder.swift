//
//  PromptBuilder.swift
//  GeminiKeyboard
//
//  Created by Antigravity on 8/6/26.
//

import Foundation

public struct PromptBuilder {
    
    /// Builds the Gemini prompt based on the selected writing style and the user's input text.
    /// - Parameters:
    ///   - style: The selected WritingStyle preset.
    ///   - text: The current input text to improve.
    /// - Returns: A complete system instructions prompt suitable for Gemini.
    public static func build(for style: WritingStyle, text: String) -> String {
        let basePrompt: String
        
        switch style {
        case .improve:
            basePrompt = """
            You are an expert writing assistant. Polish and improve the following text.
            Your goals:
            - Improve phrasing, vocabulary, and sentence flow.
            - Correct any minor typos or errors.
            - Maintain the original meaning, relative length, and core details of the user's text.
            - Preserve the original markdown or formatting if present.
            """
            
        case .friendly:
            basePrompt = """
            You are an expert writing assistant. Convert the following text into a friendly, warm, casual, and conversational style.
            Your goals:
            - Make the tone approachable and polite.
            - Maintain the original core message and meaning.
            - Do not make it overly silly unless the input calls for it.
            """
            
        case .professional:
            basePrompt = """
            You are an expert copywriter. Convert the following text into a professional, polite, executive, and business-appropriate style.
            Your goals:
            - Use formal vocabulary and clear syntax.
            - Remove conversational fillers, slang, or chat shorthands.
            - Maintain all critical business details and dates from the original message.
            """
            
        case .grammar:
            basePrompt = """
            You are a strict copy editor and proofreader. Correct all spelling, grammar, punctuation, and structural syntax errors in the following text.
            Your goals:
            - Strictly fix errors, typos, and formatting mistakes.
            - Return the corrected version while preserving the original sentence layouts, tone, and length.
            - Fix chat shorthands (e.g., 'u' -> 'you', 'r' -> 'are') to proper English.
            """
            
        case .shorten:
            basePrompt = """
            You are an expert text editor. Condense, shorten, and summarize the following text to make it brief, punchy, and direct.
            Your goals:
            - Eliminate redundant phrases and unnecessary details.
            - Retain the key message and essential call-to-actions.
            """
            
        case .expand:
            basePrompt = """
            You are a creative writer. Expand and elaborate on the core ideas in the following text.
            Your goals:
            - Flesh out the points, adding relevant details, background context, or supportive phrasing.
            - Keep the output natural, reading like a human wrote it.
            - Do not repeat yourself just to pad the length.
            """
            
        case .translate:
            basePrompt = """
            You are an expert translator. Translate the following text into clear, fluent English.
            Your goals:
            - If the text is already written in English, translate it to fluent Spanish.
            - Provide a natural translation that matches local language idioms instead of a word-for-word translation.
            """
        }
        
        return """
        \(basePrompt)

        CRITICAL OUTPUT REQUIREMENTS:
        - Output ONLY the finished rewrote/improved result.
        - Do NOT wrap your output in quotes.
        - Do NOT include any introductory sentences (like "Here is the response:"), explanations, footnotes, or formatting markers.
        - Start directly with the improved text.

        Original User Text:
        \(text)

        Improved Text Output:
        """
    }
}
