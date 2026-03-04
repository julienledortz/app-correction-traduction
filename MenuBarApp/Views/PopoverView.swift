import SwiftUI

struct PopoverView: View {
    @StateObject private var viewModel = PopoverViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "text.bubble.fill")
                    .foregroundColor(.accentColor)
                Text("Correction & Traduction")
                    .font(.headline)
                Spacer()
                Button(action: { viewModel.showSettings.toggle() }) {
                    Image(systemName: "gear")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                Button(action: { NSApplication.shared.terminate(nil) }) {
                    Image(systemName: "xmark.circle")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding()

            Divider()

            // Input area
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Texte source")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    if !viewModel.inputText.isEmpty || !viewModel.resultText.isEmpty {
                        Button("Effacer") {
                            viewModel.clear()
                        }
                        .font(.caption)
                        .buttonStyle(.plain)
                        .foregroundColor(.red)
                    }
                    Button("Coller") {
                        viewModel.pasteFromClipboard()
                    }
                    .font(.caption)
                    .buttonStyle(.plain)
                    .foregroundColor(.accentColor)
                }

                TextEditor(text: $viewModel.inputText)
                    .font(.body)
                    .frame(minHeight: 100, maxHeight: 140)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.secondary.opacity(0.2))
                    )
            }
            .padding(.horizontal)
            .padding(.top, 12)

            // Action buttons
            HStack(spacing: 12) {
                Button(action: { viewModel.performAction(.correct) }) {
                    Label("Corriger", systemImage: "checkmark.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.inputText.isEmpty || viewModel.isLoading)

                // Language picker + Translate
                HStack(spacing: 8) {
                    Picker("", selection: $viewModel.selectedLanguage) {
                        ForEach(Language.all) { lang in
                            Text("\(lang.flag) \(lang.name)").tag(lang)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 130)

                    Button(action: { viewModel.performAction(.translate) }) {
                        Label("Traduire", systemImage: "globe")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .disabled(viewModel.inputText.isEmpty || viewModel.isLoading)
                }
            }
            .padding(.horizontal)
            .padding(.top, 12)

            // Loading indicator
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(0.8)
                    .padding(.top, 8)
            }

            // Result area
            if !viewModel.resultText.isEmpty || viewModel.errorMessage != nil {
                Divider()
                    .padding(.top, 12)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Résultat")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        if !viewModel.resultText.isEmpty {
                            Button(action: { viewModel.copyResult() }) {
                                Label(viewModel.copied ? "Copié !" : "Copier", systemImage: viewModel.copied ? "checkmark" : "doc.on.doc")
                                    .font(.caption)
                            }
                            .buttonStyle(.plain)
                            .foregroundColor(viewModel.copied ? .green : .accentColor)
                        }
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.body)
                            .foregroundColor(.red)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                    } else {
                        ScrollView {
                            Text(viewModel.resultText)
                                .font(.body)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxHeight: 140)
                        .padding(8)
                        .background(Color(nsColor: .controlBackgroundColor))
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.secondary.opacity(0.2))
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }

            Spacer(minLength: 12)
        }
        .frame(width: 420, height: 500)
        .sheet(isPresented: $viewModel.showSettings) {
            SettingsView()
                .frame(width: 400, height: 350)
        }
        .onAppear {
            viewModel.autoPasteIfEnabled()
        }
    }
}

// MARK: - ViewModel

@MainActor
final class PopoverViewModel: ObservableObject {
    @Published var inputText = ""
    @Published var resultText = ""
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var copied = false
    @Published var showSettings = false
    @Published var selectedLanguage: Language = Language.all[0] // Français par défaut

    @AppStorage("autoPasteClipboard") private var autoPasteClipboard = true

    func pasteFromClipboard() {
        if let text = ClipboardService.shared.getText() {
            inputText = text
        }
    }

    func clear() {
        inputText = ""
        resultText = ""
        errorMessage = nil
    }

    func autoPasteIfEnabled() {
        if autoPasteClipboard {
            pasteFromClipboard()
        }
    }

    func copyResult() {
        ClipboardService.shared.setText(resultText)
        copied = true
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            copied = false
        }
    }

    func performAction(_ action: ActionType) {
        guard !inputText.isEmpty else { return }

        isLoading = true
        errorMessage = nil
        resultText = ""

        Task {
            do {
                let result = try await LLMService.shared.process(
                    text: inputText,
                    action: action,
                    targetLanguage: action == .translate ? selectedLanguage : nil
                )
                resultText = result
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
