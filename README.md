# WaarNaarToe

Een iOS-app in SwiftUI die op basis van jouw reisvoorkeuren via AI een persoonlijke **top 3 vakantiebestemmingen** genereert.

---

## Vereisten

- Xcode 15+
- iOS 17.0+ (simulator of fysiek apparaat)
- Een Anthropic API-key: https://console.anthropic.com

---

## API-key instellen

De API-key wordt **nooit** in de broncode opgeslagen. Hij wordt veilig bewaard in de iOS Keychain.

**Optie 1 — Via de app (aanbevolen):**
1. Open de app
2. Tik op het tandwiel-icoon (⚙️) rechtsboven op het startscherm
3. Voer je Anthropic API-key in (`sk-ant-...`)
4. Tik op "Sla sleutel op"

**Optie 2 — Simulator via Scheme Environment Variable:**
1. In Xcode: Product → Scheme → Edit Scheme
2. Voeg onder "Run → Arguments → Environment Variables" toe:
   - Name: `ANTHROPIC_API_KEY` / Value: jouw sleutel

---

## Project openen in Xcode

1. Maak een nieuw Xcode-project aan:
   - **File → New → Project → App**
   - Product Name: `WaarNaarToe`
   - Bundle Identifier: `nl.jouwnaam.waarnaartooe`
   - Interface: SwiftUI
   - Minimum Deployment: iOS 17.0

2. Voeg alle Swift-bestanden toe vanuit de mappen:
   - `WaarNaarToeApp.swift`, `ContentView.swift`
   - `Models/`, `Views/`, `ViewModels/`, `Services/`, `Extensions/`

3. Vervang de automatisch gegenereerde `Info.plist` met de meegeleverde versie uit `Resources/`

4. Build & Run op de simulator (⌘+R)

---

## Bestandsstructuur

```
WaarNaarToe/
├── WaarNaarToeApp.swift
├── ContentView.swift
├── Extensions/
│   └── Color+Hex.swift
├── Models/
│   ├── QuestionModel.swift
│   └── DestinationResult.swift
├── Views/
│   ├── OnboardingView.swift
│   ├── QuizView.swift
│   ├── SummaryView.swift
│   ├── ResultsView.swift
│   └── SettingsView.swift
├── ViewModels/
│   └── QuizViewModel.swift
├── Services/
│   └── AnthropicService.swift
└── Resources/
    └── Info.plist
```

---

## Toekomstige uitbreidingsideeën

- **Foto's via Unsplash API** — echte bestemmingsfoto's op de result-cards
- **Favorieten opslaan** — bewaar top 3's lokaal met SwiftData
- **Offline caching** — sla laatste resultaten op voor offline bekijken
- **Gedeeld profiel** — exporteer reisprofiel als QR-code
- **Widgets** — dagelijks een inspirerende bestemming op het thuisscherm
- **Meer talen** — vertaal de UI naar Engels, Duits, Frans
- **Kaartintegratie** — toon bestemmingen op een MapKit-kaart
