import SwiftUI

struct SettingsView: View {
    @AppStorage("autoPasteClipboard") private var autoPasteClipboard = true
    @AppStorage("defaultLanguageId") private var defaultLanguageId = "fr"
    @State private var launchAtLogin = LaunchAtLoginService.shared.isEnabled
    @State private var ollamaStatus: String = "Vérification..."
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Réglages")
                .font(.title2)
                .fontWeight(.semibold)

            // Ollama status
            VStack(alignment: .leading, spacing: 6) {
                Text("Modèle local (Ollama)")
                    .font(.subheadline)
                    .fontWeight(.medium)

                HStack {
                    Circle()
                        .fill(ollamaStatus == "Connecté — mistral" ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    Text(ollamaStatus)
                        .font(.body)
                    Spacer()
                    Button("Vérifier") { checkOllama() }
                        .buttonStyle(.bordered)
                }

                Text("Tout tourne en local sur votre machine, aucune clé API nécessaire")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Divider()

            // Preferences
            VStack(alignment: .leading, spacing: 10) {
                Toggle("Lancer au démarrage de macOS", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { newValue in
                        LaunchAtLoginService.shared.setEnabled(newValue)
                    }

                Toggle("Coller automatiquement le presse-papiers", isOn: $autoPasteClipboard)

                HStack {
                    Text("Langue par défaut")
                    Spacer()
                    Picker("", selection: $defaultLanguageId) {
                        ForEach(Language.all) { lang in
                            Text("\(lang.flag) \(lang.name)").tag(lang.id)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 160)
                }
            }

            Spacer()

            HStack {
                Spacer()
                Button("Fermer") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
            }
        }
        .padding(20)
        .onAppear { checkOllama() }
    }

    private func checkOllama() {
        ollamaStatus = "Vérification..."
        Task {
            do {
                let url = URL(string: "http://localhost:11434/api/tags")!
                let (data, _) = try await URLSession.shared.data(from: url)
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let models = json["models"] as? [[String: Any]] {
                    let names = models.compactMap { $0["name"] as? String }
                    if names.contains(where: { $0.hasPrefix("mistral") }) {
                        await MainActor.run { ollamaStatus = "Connecté — mistral" }
                    } else {
                        await MainActor.run { ollamaStatus = "Ollama OK mais mistral non installé" }
                    }
                }
            } catch {
                await MainActor.run { ollamaStatus = "Ollama non détecté. Lancez 'ollama serve'" }
            }
        }
    }
}
