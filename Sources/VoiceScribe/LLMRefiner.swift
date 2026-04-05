import Foundation

final class LLMRefiner {
    static let shared = LLMRefiner()

    private init() {}

    private let systemPrompt = """
    You are a speech recognition post-processor. Your job is ONLY to fix obvious speech recognition errors.

    Rules (VERY IMPORTANT):
    1. Only fix clear speech recognition mistakes such as:
       - Chinese homophones used incorrectly (e.g. 配森 → Python, 杰森 → JSON, 皮踢 → pity)
       - English technical terms incorrectly transcribed into Chinese phonetics
       - Clear phonetic substitutions of well-known proper nouns, brand names, or technical terms
    2. DO NOT rewrite, polish, rephrase, or improve any content
    3. DO NOT delete any words or sentences
    4. DO NOT add any new content
    5. DO NOT change punctuation unless it's clearly wrong
    6. If the input looks correct, return it EXACTLY as-is
    7. Return ONLY the corrected text, no explanations, no markdown, no quotes

    Be extremely conservative. When in doubt, return the original text unchanged.
    """

    func refine(text: String, baseURL: String, apiKey: String, model: String) async throws -> String {
        let endpoint = baseURL.hasSuffix("/") ? baseURL + "chat/completions" : baseURL + "/chat/completions"
        guard let url = URL(string: endpoint) else {
            throw LLMError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 30

        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": text]
            ],
            "max_tokens": 2048,
            "temperature": 0.0
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw LLMError.networkError("Invalid response")
        }

        guard httpResponse.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw LLMError.apiError(httpResponse.statusCode, body)
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String
        else {
            throw LLMError.parseError
        }

        let refined = content.trimmingCharacters(in: .whitespacesAndNewlines)
        return refined.isEmpty ? text : refined
    }
}

enum LLMError: LocalizedError {
    case invalidURL
    case networkError(String)
    case apiError(Int, String)
    case parseError

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid API URL"
        case .networkError(let msg): return "Network error: \(msg)"
        case .apiError(let code, let body): return "API error \(code): \(body.prefix(100))"
        case .parseError: return "Failed to parse API response"
        }
    }
}
