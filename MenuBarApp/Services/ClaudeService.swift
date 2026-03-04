import Foundation

final class LLMService {
    static let shared = LLMService()

    private let ollamaURL = URL(string: "http://localhost:11434/api/chat")!
    private let model = "mistral"

    private init() {}

    struct APIError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    func process(text: String, action: ActionType, targetLanguage: Language? = nil) async throws -> String {
        var request = URLRequest(url: ollamaURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.timeoutInterval = 60

        let body: [String: Any] = [
            "model": model,
            "stream": false,
            "messages": [
                [
                    "role": "system",
                    "content": action.systemPrompt
                ],
                [
                    "role": "user",
                    "content": action.userPrompt(text: text, targetLanguage: targetLanguage)
                ]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError(message: "Réponse invalide du serveur.")
        }

        guard httpResponse.statusCode == 200 else {
            throw APIError(message: "Erreur Ollama (code \(httpResponse.statusCode)). Vérifiez qu'Ollama est lancé.")
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let message = json["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw APIError(message: "Impossible de lire la réponse d'Ollama.")
        }

        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
