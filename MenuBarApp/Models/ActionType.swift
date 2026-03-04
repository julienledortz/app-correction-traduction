import Foundation

enum ActionType: String, CaseIterable {
    case correct = "Corriger"
    case translate = "Traduire"

    var systemPrompt: String {
        switch self {
        case .correct:
            return "Tu es un correcteur orthographique et grammatical expert. Corrige le texte sans modifier le sens ni le style. Retourne uniquement le texte corrigé, sans explication."
        case .translate:
            return "Tu es un traducteur professionnel. Traduis le texte de manière naturelle et fidèle. Retourne uniquement la traduction, sans explication."
        }
    }

    func userPrompt(text: String, targetLanguage: Language? = nil) -> String {
        switch self {
        case .correct:
            return "Corrige l'orthographe et la grammaire du texte suivant sans en modifier le sens ni le style. Retourne uniquement le texte corrigé :\n\n\(text)"
        case .translate:
            let lang = targetLanguage?.name ?? "anglais"
            return "Traduis le texte suivant en \(lang). Retourne uniquement la traduction :\n\n\(text)"
        }
    }
}
