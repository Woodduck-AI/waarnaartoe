import SwiftUI

struct SettingsView: View {
    let onDismiss: () -> Void

    @State private var apiKey: String = ""
    @State private var saved = false

    var body: some View {
        NavigationView {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Anthropic API-sleutel", systemImage: "key.fill")
                            .font(.headline)

                        SecureField("sk-ant-...", text: $apiKey)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .font(.system(.body, design: .monospaced))
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("API-configuratie")
                } footer: {
                    Text("Je sleutel wordt veilig opgeslagen in de iOS Keychain en nooit gedeeld. Verkrijg een sleutel via console.anthropic.com")
                }

                Section {
                    Button(action: saveKey) {
                        HStack {
                            Image(systemName: saved ? "checkmark.circle.fill" : "square.and.arrow.down")
                                .foregroundColor(saved ? .green : Color(hex: "#FF6B35"))
                            Text(saved ? "Opgeslagen!" : "Sla sleutel op")
                                .foregroundColor(saved ? .green : Color(hex: "#FF6B35"))
                                .fontWeight(.semibold)
                        }
                    }

                    if Keychain.load() != nil {
                        Button(role: .destructive) {
                            Keychain.delete()
                            apiKey = ""
                        } label: {
                            Label("Verwijder API-sleutel", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle("Instellingen")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Sluiten", action: onDismiss)
                }
            }
            .onAppear {
                apiKey = Keychain.load() ?? ""
            }
        }
    }

    private func saveKey() {
        let trimmed = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        Keychain.save(trimmed)
        saved = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            saved = false
        }
    }
}
