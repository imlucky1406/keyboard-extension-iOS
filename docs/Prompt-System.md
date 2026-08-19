# Gemini Prompt System Specification 💬

The extension communicates with Google Gemini models using highly structured instruction templates. These prompts enforce style, restrict formatting noise (such as Markdown blocks or prefix notes), and configure the output format.

---

## 💡 The 8 Writing Presets

These selections rewrite highlighted text inside text inputs. The instructions are sent to `background.js` under the `IMPROVE_TEXT` route.

| Preset | Icon | Purpose | Prompt Target Content / Instruction |
| :--- | :---: | :--- | :--- |
| **Quick Correct** | `💡` | Strictly repair typos, grammar, and syntax. | *"Check spelling and grammar. Correct all spelling, grammar, punctuation, and wording errors. Do NOT add any extra introductory text, notes, warnings, or comments. Return ONLY the final corrected text. Preserve the original sentence structures, length, tone, and formatting as closely as possible."* |
| **Improve it** | `🪄` | Polish grammar and phrasing flow. | *"Improve grammar, spelling, flow and polish this text. Maintain the original message."* |
| **Professional Tone** | `💼` | Rewrite inputs in formal business styling. | *"Convert this text into a professional, polite, and formal business tone."* |
| **Casual Tone** | `👋` | Make text warm and conversational. | *"Convert this text into a friendly, warm, casual, and conversational tone."* |
| **Gen Z Tone** | `💀` | Translate prose using current slang. | *"Convert this text into a Gen Z tone using popular slang like 'fr fr', 'no cap', 'bet', 'slay', 'lowkey', 'skibidi', etc., while keeping the original meaning."* |
| **Make Concise** | `📝` | Reduce clutter to make prose punchy. | *"Condense this text to make it clean, brief, concise, and punchy."* |
| **Simplify & Format** | `📋` | Structure sentences into easy layout lists. | *"Format this text into a clean, understandable, and well-structured statement. Use bullet points and appropriate spacing, but keep the statement exactly as it is without truncating or making it minimal."* |
| **Counterarguments** | `⚖️` | Provide structural objections for review. | *"Analyze this statement and politely suggest 2-3 counterarguments, potential weak areas, or objections, structured clearly."* |

---

## 🛠 Structured Grammar Checker System (JSON Schema)

When checking text inputs for errors in the background (`CHECK_GRAMMAR` request), the extension enforces a structural syntax.

### 1. System Instruction
```
You are a strict, expert copy editor and proofreader.
Your task is to identify and correct ALL spelling, grammar, punctuation, typo, and style errors in the provided text.

For each error detected:
- 'original': the exact wrong substring from the text (case-sensitive).
- 'replacement': the corrected version of the substring.
- 'description': a short explanation of the change (e.g., "Change u to you").
- 'category': the category of the error (Correctness, Spelling, Punctuation, Style).

CRITICAL INSTRUCTIONS:
1. Do not ignore minor typos, chat shorthands, slang, or case errors.
2. Swap out chat abbreviations/typos for full correct English (e.g., 'u' -> 'you', 'r' -> 'are', 'halp' -> 'help', 'hellow' -> 'hello', 'plz' -> 'please', 'i' -> 'I').
3. Output MUST strictly fit the required JSON schema format.
4. If the text has no errors, you must return an empty list of errors.
```

### 2. Output Schema Definition (JSON Schema)
```json
{
  "type": "OBJECT",
  "properties": {
    "errors": {
      "type": "ARRAY",
      "items": {
        "type": "OBJECT",
        "properties": {
          "original": { "type": "STRING" },
          "replacement": { "type": "STRING" },
          "description": { "type": "STRING" },
          "category": { "type": "STRING", "enum": ["Correctness", "Spelling", "Punctuation", "Style"] }
        },
        "required": ["original", "replacement", "description", "category"]
      }
    }
  },
  "required": ["errors"]
}
```

---

## 📝 Custom Text Draft Builder

Used to generate responses or emails from scratch inside the `Draft Builder (AI Writer View)` page.

### Generation Prompt
```
You are a writing assistant. Generate structured, high-quality text based on:
- Topic: {topic}
- Agenda/Key points to cover: {agenda}
- Intended Purpose/Format: {purpose}

CRITICAL REQUIREMENT: Output ONLY the drafted document/text.
Do NOT write titles at the top, introductions like "Here is your email:", or footnotes. Output only the copy so it is immediately insertable.
```

---

## 🎯 Key Design Guardrails for Prompts

> [!TIP]
> 1. **Zero Explanations**: All instructions must explicitly command the AI to skip greetings, introductions, or markdown prefixes (e.g., "`Here is your revised text:`"). This ensures the output can be pasted directly back into the parent DOM element.
> 2. **JSON Cleanliness**: When requesting JSON outputs, standard MIME types are requested, and the parser strips triple backtick blocks (```` ```json ````) before executing the JSON repair utility.
