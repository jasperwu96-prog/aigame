import Foundation

/// Service for communicating with the OpenAI ChatGPT API
class ChatGPTService {
    static let shared = ChatGPTService()

    private let apiURL = URL(string: "https://api.openai.com/v1/chat/completions")!
    private let apiKeyKey = "com.aiadventure.openai.apikey"

    private init() {}

    // MARK: - API Key Management

    var apiKey: String? {
        get { UserDefaults.standard.string(forKey: apiKeyKey) }
        set { UserDefaults.standard.set(newValue, forKey: apiKeyKey) }
    }

    var hasAPIKey: Bool {
        guard let key = apiKey else { return false }
        return !key.isEmpty
    }

    func clearAPIKey() {
        UserDefaults.standard.removeObject(forKey: apiKeyKey)
    }

    // MARK: - Story Generation

    func generateScene(
        playerName: String,
        chapterNumber: Int,
        sceneNumber: Int,
        previousChoices: [String],
        storyContext: String?
    ) async throws -> GeneratedScene {
        guard let apiKey = apiKey, !apiKey.isEmpty else {
            throw ChatGPTError.noAPIKey
        }

        let prompt = buildPrompt(
            playerName: playerName,
            chapterNumber: chapterNumber,
            sceneNumber: sceneNumber,
            previousChoices: previousChoices,
            storyContext: storyContext
        )

        let response = try await makeRequest(prompt: prompt)
        return try parseResponse(response)
    }

    // MARK: - Private Methods

    private func buildPrompt(
        playerName: String,
        chapterNumber: Int,
        sceneNumber: Int,
        previousChoices: [String],
        storyContext: String?
    ) -> String {
        var prompt = """
        You are a master storyteller for a mysterious text adventure game. Create atmospheric, evocative scenes with exactly 4 meaningful choices.

        RULES:
        - Write in second person ("You see...", "You feel...")
        - Keep narratives to 2-3 sentences, rich in atmosphere
        - Create exactly 4 choices that feel meaningfully different
        - Maintain a mysterious, slightly unsettling tone
        - Each choice should hint at different story directions
        - Reference the player's name naturally when appropriate

        PLAYER: \(playerName.isEmpty ? "Traveler" : playerName)
        CHAPTER: \(chapterNumber)
        SCENE: \(sceneNumber + 1) of 5
        """

        if !previousChoices.isEmpty {
            prompt += "\n\nPREVIOUS CHOICES THIS CHAPTER:\n"
            for (index, choice) in previousChoices.enumerated() {
                prompt += "- Scene \(index + 1): \(choice)\n"
            }
        }

        if let context = storyContext {
            prompt += "\n\nSTORY CONTEXT: \(context)"
        }

        if sceneNumber == 0 && chapterNumber == 1 {
            prompt += "\n\nThis is the OPENING scene. Create an intriguing beginning that draws the player into a mysterious world."
        } else if sceneNumber == 0 {
            prompt += "\n\nThis is the START of a new chapter. Create a fresh but connected continuation of the journey."
        } else if sceneNumber == 4 {
            prompt += "\n\nThis is the FINAL scene of the chapter. Build tension and create choices that feel consequential."
        }

        prompt += """


        Respond in this exact JSON format:
        {
            "narrative": "Your atmospheric narrative here...",
            "choices": [
                "First choice",
                "Second choice",
                "Third choice",
                "Fourth choice"
            ]
        }

        Only respond with valid JSON, no other text.
        """

        return prompt
    }

    private func makeRequest(prompt: String) async throws -> String {
        var request = URLRequest(url: apiURL)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey!)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [
                ["role": "system", "content": "You are a creative storyteller for an atmospheric text adventure game. Always respond with valid JSON only."],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.8,
            "max_tokens": 500
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ChatGPTError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200:
            break
        case 401:
            throw ChatGPTError.invalidAPIKey
        case 429:
            throw ChatGPTError.rateLimited
        case 500...599:
            throw ChatGPTError.serverError
        default:
            throw ChatGPTError.httpError(httpResponse.statusCode)
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw ChatGPTError.parseError
        }

        return content
    }

    private func parseResponse(_ response: String) throws -> GeneratedScene {
        // Clean the response - remove markdown code blocks if present
        var cleanedResponse = response
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if cleanedResponse.hasPrefix("```json") {
            cleanedResponse = String(cleanedResponse.dropFirst(7))
        } else if cleanedResponse.hasPrefix("```") {
            cleanedResponse = String(cleanedResponse.dropFirst(3))
        }

        if cleanedResponse.hasSuffix("```") {
            cleanedResponse = String(cleanedResponse.dropLast(3))
        }

        cleanedResponse = cleanedResponse.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = cleanedResponse.data(using: .utf8),
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let narrative = json["narrative"] as? String,
              let choices = json["choices"] as? [String],
              choices.count == 4 else {
            throw ChatGPTError.parseError
        }

        return GeneratedScene(narrative: narrative, choices: choices)
    }
}

// MARK: - Models

struct GeneratedScene {
    let narrative: String
    let choices: [String]
}

enum ChatGPTError: LocalizedError {
    case noAPIKey
    case invalidAPIKey
    case rateLimited
    case serverError
    case httpError(Int)
    case invalidResponse
    case parseError
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "No API key configured"
        case .invalidAPIKey:
            return "Invalid API key"
        case .rateLimited:
            return "Rate limited - please wait"
        case .serverError:
            return "Server error - try again"
        case .httpError(let code):
            return "Request failed (\(code))"
        case .invalidResponse:
            return "Invalid response from server"
        case .parseError:
            return "Could not parse response"
        case .networkError(let error):
            return error.localizedDescription
        }
    }
}
