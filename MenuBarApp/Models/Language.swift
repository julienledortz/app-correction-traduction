import Foundation

struct Language: Identifiable, Hashable {
    let id: String
    let name: String
    let flag: String

    static let all: [Language] = [
        Language(id: "fr", name: "Français", flag: "🇫🇷"),
        Language(id: "en", name: "Anglais", flag: "🇬🇧"),
        Language(id: "es", name: "Espagnol", flag: "🇪🇸"),
        Language(id: "de", name: "Allemand", flag: "🇩🇪"),
        Language(id: "it", name: "Italien", flag: "🇮🇹"),
        Language(id: "pt", name: "Portugais", flag: "🇵🇹"),
        Language(id: "nl", name: "Néerlandais", flag: "🇳🇱"),
        Language(id: "ja", name: "Japonais", flag: "🇯🇵"),
        Language(id: "zh", name: "Chinois", flag: "🇨🇳"),
        Language(id: "ar", name: "Arabe", flag: "🇸🇦"),
    ]
}
