import AppKit

final class SettingsWindowController: NSWindowController {
    private var apiBaseURLField: NSTextField!
    private var apiKeyField: NSSecureTextField!
    private var modelField: NSTextField!
    private var statusLabel: NSTextField!

    convenience init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 260),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "LLM Refinement Settings"
        window.center()
        self.init(window: window)
        setupUI()
        loadSettings()
    }

    private func setupUI() {
        guard let contentView = window?.contentView else { return }

        let padding: CGFloat = 20
        let labelWidth: CGFloat = 110
        let fieldX = padding + labelWidth + 8
        let fieldWidth = 480 - fieldX - padding
        var y: CGFloat = 190

        func makeLabel(_ text: String) -> NSTextField {
            let f = NSTextField(labelWithString: text)
            f.alignment = .right
            f.frame = NSRect(x: padding, y: y + 2, width: labelWidth, height: 22)
            return f
        }

        // API Base URL
        let urlLabel = makeLabel("API Base URL:")
        contentView.addSubview(urlLabel)

        apiBaseURLField = NSTextField(frame: NSRect(x: fieldX, y: y, width: fieldWidth, height: 24))
        apiBaseURLField.placeholderString = "https://api.openai.com/v1"
        contentView.addSubview(apiBaseURLField)
        y -= 40

        // API Key
        let keyLabel = makeLabel("API Key:")
        keyLabel.frame.origin.y = y + 2
        contentView.addSubview(keyLabel)

        apiKeyField = NSSecureTextField(frame: NSRect(x: fieldX, y: y, width: fieldWidth, height: 24))
        apiKeyField.placeholderString = "sk-..."
        contentView.addSubview(apiKeyField)
        y -= 40

        // Model
        let modelLabel = makeLabel("Model:")
        modelLabel.frame.origin.y = y + 2
        contentView.addSubview(modelLabel)

        modelField = NSTextField(frame: NSRect(x: fieldX, y: y, width: fieldWidth, height: 24))
        modelField.placeholderString = "gpt-4o-mini"
        contentView.addSubview(modelField)
        y -= 50

        // Status label
        statusLabel = NSTextField(labelWithString: "")
        statusLabel.frame = NSRect(x: padding, y: y, width: 480 - 2 * padding, height: 20)
        statusLabel.textColor = .secondaryLabelColor
        statusLabel.alignment = .center
        statusLabel.font = .systemFont(ofSize: 12)
        contentView.addSubview(statusLabel)
        y -= 40

        // Buttons
        let testButton = NSButton(title: "Test Connection", target: self, action: #selector(testConnection))
        testButton.frame = NSRect(x: fieldX, y: y, width: 140, height: 32)
        testButton.bezelStyle = .rounded
        contentView.addSubview(testButton)

        let saveButton = NSButton(title: "Save", target: self, action: #selector(saveSettings))
        saveButton.frame = NSRect(x: fieldX + 150, y: y, width: 80, height: 32)
        saveButton.bezelStyle = .rounded
        saveButton.keyEquivalent = "\r"
        contentView.addSubview(saveButton)

        let clearKeyButton = NSButton(title: "Clear Key", target: self, action: #selector(clearKey))
        clearKeyButton.frame = NSRect(x: fieldX + 240, y: y, width: 90, height: 32)
        clearKeyButton.bezelStyle = .rounded
        contentView.addSubview(clearKeyButton)
    }

    private func loadSettings() {
        apiBaseURLField.stringValue = UserDefaults.standard.string(forKey: "llmAPIBaseURL") ?? "https://api.openai.com/v1"
        apiKeyField.stringValue = UserDefaults.standard.string(forKey: "llmAPIKey") ?? ""
        modelField.stringValue = UserDefaults.standard.string(forKey: "llmModel") ?? "gpt-4o-mini"
    }

    @objc private func saveSettings() {
        let baseURL = apiBaseURLField.stringValue.trimmingCharacters(in: .whitespaces)
        let apiKey = apiKeyField.stringValue.trimmingCharacters(in: .whitespaces)
        let model = modelField.stringValue.trimmingCharacters(in: .whitespaces)

        UserDefaults.standard.set(baseURL.isEmpty ? "https://api.openai.com/v1" : baseURL, forKey: "llmAPIBaseURL")
        UserDefaults.standard.set(apiKey, forKey: "llmAPIKey")
        UserDefaults.standard.set(model.isEmpty ? "gpt-4o-mini" : model, forKey: "llmModel")

        statusLabel.stringValue = "Settings saved."
        statusLabel.textColor = .systemGreen

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.statusLabel.stringValue = ""
        }
    }

    @objc private func clearKey() {
        apiKeyField.stringValue = ""
        UserDefaults.standard.removeObject(forKey: "llmAPIKey")
        statusLabel.stringValue = "API Key cleared."
        statusLabel.textColor = .secondaryLabelColor
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.statusLabel.stringValue = ""
        }
    }

    @objc private func testConnection() {
        let baseURL = apiBaseURLField.stringValue.trimmingCharacters(in: .whitespaces)
        let apiKey = apiKeyField.stringValue.trimmingCharacters(in: .whitespaces)
        let model = modelField.stringValue.trimmingCharacters(in: .whitespaces)

        guard !apiKey.isEmpty else {
            statusLabel.stringValue = "Please enter an API Key."
            statusLabel.textColor = .systemOrange
            return
        }

        statusLabel.stringValue = "Testing..."
        statusLabel.textColor = .secondaryLabelColor

        Task {
            do {
                let result = try await LLMRefiner.shared.refine(
                    text: "Hello, test.",
                    baseURL: baseURL.isEmpty ? "https://api.openai.com/v1" : baseURL,
                    apiKey: apiKey,
                    model: model.isEmpty ? "gpt-4o-mini" : model
                )
                await MainActor.run {
                    self.statusLabel.stringValue = "Connection OK! Response: \(result.prefix(40))"
                    self.statusLabel.textColor = .systemGreen
                }
            } catch {
                await MainActor.run {
                    self.statusLabel.stringValue = "Error: \(error.localizedDescription)"
                    self.statusLabel.textColor = .systemRed
                }
            }
        }
    }
}
