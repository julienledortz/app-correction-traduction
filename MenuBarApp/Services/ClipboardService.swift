import AppKit

final class ClipboardService {
    static let shared = ClipboardService()

    private init() {}

    func getText() -> String? {
        NSPasteboard.general.string(forType: .string)
    }

    func setText(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}
