import Foundation
import Security

// MARK: - Keychain helper

enum Keychain {
    private static let service = "nl.waarnaartooe.apikey"
    private static let account = "anthropic_api_key"

    static func save(_ value: String) {
        guard let data = value.data(using: .utf8) else { return }
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecValueData: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load() -> String? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let string = String(data: data, encoding: .utf8) else { return nil }
        return string
    }

    static func delete() {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Anthropic Service

enum AnthropicError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case httpError(Int, String)
    case decodingError(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Geen API-sleutel gevonden. Ga naar Instellingen om je Anthropic API-key in te voeren."
        case .invalidResponse:
            return "Ongeldig antwoord van de server."
        case .httpError(let code, let message):
            return "Serverfout \(code): \(message)"
        case .decodingError(let details):
            return "Kon het antwoord niet verwerken: \(details)"
        }
    }
}

class AnthropicService {
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    private let model = "claude-sonnet-4-20250514"
    private let anthropicVersion = "2023-06-01"

    private var apiKey: String? {
        Keychain.load()
    }

    func fetchDestinations(answers: QuizAnswers) async throws -> [DestinationResult] {
        guard let key = apiKey, !key.isEmpty else {
            throw AnthropicError.missingAPIKey
        }

        let userPrompt = buildUserPrompt(from: answers)
        let systemPrompt = """
Je bent een expert reisadviseur. Op basis van de ingevulde reisvoorkeuren van de gebruiker geef je een top 3 van vakantiebestemmingen.

Reageer UITSLUITEND in geldige JSON, zonder markdown, zonder uitleg buiten de JSON.
Gebruik dit formaat:

{
  "destinations": [
    {
      "rank": 1,
      "country": "string",
      "city_or_region": "string",
      "tagline": "string (max 10 woorden, pakkend)",
      "reasons": ["string", "string", "string", "string", "string"],
      "estimated_budget_pp": "string (bijv. '€800 – €1.200')",
      "climate_in_period": "string (bijv. '28°C, zonnig, weinig regen')",
      "best_for": "string (één zin samenvatting waarom dit #1 is)",
      "isRevisit": false,
      "revisitReason": null,
      "travel_time_from_departure": "string of null (bijv. '±9 uur rijden vanuit Groningen')",
      "route_stops": null
    }
  ]
}

Geef altijd precies 3 bestemmingen terug. Stem de keuzes nauwkeurig af op het profiel.

Belangrijke regels voor de landselectie:
1. Landen in de uitsluitingslijst mogen NOOIT voorkomen in de top 3, ook niet als stad of regio binnen dat land.
2. Landen die de gebruiker al heeft bezocht mogen wel worden aanbevolen. Zet dan "isRevisit" op true en geef in "revisitReason" één zin die uitlegt wat er nieuw of anders te beleven is ten opzichte van een eerste bezoek. Bij niet-herbezoeken: zet "isRevisit" op false en "revisitReason" op null.
3. Als er weinig landen zijn uitgesloten en de beste match toch een uitgesloten land is, kies dan het eerstvolgende beste alternatief zonder dat te vermelden.

Geografische reisafstand-regel (STRIKT):
- Bereken voor elk vervoersmiddel of de bestemming realistisch bereikbaar is vanuit het opgegeven vertrekpunt binnen de maximale reistijd.
- Voor AUTO: gebruik realistische rijtijden (inclusief normale pauzes). Rijdt iemand vanuit Groningen met max 12 uur? Dan vallen bestemmingen als Montenegro (±14u), Zuid-Italië (±16u) en Griekenland (±24u) af.
- Voor TREIN: gebruik Europese treinverbindingen inclusief overstappen.
- Voor VLIEGTUIG: check vluchttijd + transfer vanaf het dichtstbijzijnde grote vliegveld.
- Combinaties (bijv. auto + ferry): tel totale reistijd inclusief wachttijden.
- Vul "travel_time_from_departure" ALTIJD in als een vertrekpunt is opgegeven (bijv. '±9 uur rijden vanuit Groningen'). Laat het null als geen vertrekpunt is opgegeven.
- Als een bestemming net buiten de maximale reistijd valt (±1 uur), mag je hem opnemen maar MOET je dit eerlijk benoemen in de reasons.

Vakantievorm-regel:
- "Op één plek": adviseer één specifieke stad, badplaats of regio. Geen rondreis-routes. Zet route_stops op null.
- "Uitvalsbasis met dagtrips": adviseer één centrale locatie met 3–4 concrete dagtrip-suggesties in de reasons. Zet route_stops op null.
- "Rondreis": schets een beknopte route van 3–5 stops in het route_stops array (bijv. ["Lissabon", "Alentejo", "Algarve"]). Pas aan op reisduur.
- "Verrás me": kies zelf de beste vakantievorm op basis van het totaalprofiel. Vermeld je keuze en reden in de reasons. Zet route_stops alleen in als je kiest voor een rondreis.
- Pas de city_or_region, reasons en toon aan op de gekozen vakantievorm.
"""

        let body: [String: Any] = [
            "model": model,
            "max_tokens": 1500,
            "system": systemPrompt,
            "messages": [
                ["role": "user", "content": userPrompt]
            ]
        ]

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(key, forHTTPHeaderField: "x-api-key")
        request.setValue(anthropicVersion, forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AnthropicError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            let responseText = String(data: data, encoding: .utf8) ?? "Onbekende fout"
            throw AnthropicError.httpError(httpResponse.statusCode, responseText)
        }

        // Parse Anthropic response envelope
        struct AnthropicResponse: Codable {
            struct Content: Codable {
                let type: String
                let text: String
            }
            let content: [Content]
        }

        let envelope = try JSONDecoder().decode(AnthropicResponse.self, from: data)
        guard let text = envelope.content.first?.text else {
            throw AnthropicError.invalidResponse
        }

        // Strip mogelijke markdown-wrappers defensief
        let cleanJSON = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleanJSON.data(using: .utf8) else {
            throw AnthropicError.decodingError("Kon JSON niet omzetten naar data")
        }

        do {
            let decoded = try JSONDecoder().decode(DestinationsResponse.self, from: jsonData)
            return decoded.destinations.sorted { $0.rank < $1.rank }
        } catch {
            throw AnthropicError.decodingError(error.localizedDescription)
        }
    }

    private func buildUserPrompt(from a: QuizAnswers) -> String {
        let visitedNames = a.visitedCountries.compactMap { Country.name(for: $0) }.sorted().joined(separator: ", ")
        let excludedNames = a.excludedCountries.compactMap { Country.name(for: $0) }.sorted().joined(separator: ", ")
        let vertrekpunt: String
        if !a.departureCity.isEmpty || !a.alternativeDeparture.isEmpty {
            let city = a.vertrekVanafWoonplaats ? a.departureCity : a.alternativeDeparture
            vertrekpunt = city.isEmpty ? "Niet opgegeven" : city
        } else {
            vertrekpunt = a.vertrekpunt.isEmpty ? "Niet opgegeven" : a.vertrekpunt
        }

        return """
Hier zijn de reisvoorkeuren van de gebruiker:

- Reisgezelschap: \(a.reisgezelschap.isEmpty ? "Niet opgegeven" : a.reisgezelschap)
- Kinderen mee: \(a.kinderenMee ? "ja" : "nee")
- Beperkte mobiliteit: \(a.beperkeMobiliteit ? "ja" : "nee")
- Reisduur: \(a.reisduur.isEmpty ? "Niet opgegeven" : a.reisduur)
- Vertrekperiode: \(a.vertrekperiode.isEmpty ? "Flexibel" : a.vertrekperiode)
- Flexibele data: \(a.flexibeleData ? "ja" : "nee")
- Budget per persoon: €\(Int(a.budgetPerPersoon))
- Gewenste accommodatie: \(a.accommodatieTypes.isEmpty ? "Geen voorkeur" : a.accommodatieTypes.joined(separator: ", "))
- Vervoer: \(a.vervoerTypes.isEmpty ? "Geen voorkeur" : a.vervoerTypes.joined(separator: ", "))
- Max reistijd: \(a.maxReistijd.isEmpty ? "Niet opgegeven" : a.maxReistijd)
- Vertrekpunt: \(vertrekpunt)
- Vakantievorm: \(a.vacationStyle.rawValue)
- Gewenste temperatuur: \(Int(a.gewensteTemperatuur))°C
- Landschap: \(a.landschapTypes.isEmpty ? "Geen voorkeur" : a.landschapTypes.joined(separator: ", "))
- Zon vereist: \(a.zonVereist ? "ja" : "nee")
- Vakantie-activiteiten: \(a.vakantieStijlen.isEmpty ? "Geen voorkeur" : a.vakantieStijlen.joined(separator: ", "))
- Verblijfsvoorkeur: \(a.verblijfsvoorkeur.isEmpty ? "Geen voorkeur" : a.verblijfsvoorkeur)
- Zwembad gewenst: \(a.zwembadGewenst ? "ja" : "nee")
- Huisdier mee: \(a.huisdierMee ? "ja" : "nee")
- Voorkeur regio: \(a.voorkeurRegio.isEmpty ? "Geen voorkeur" : a.voorkeurRegio.joined(separator: ", "))
- Drukte toeristen: \(a.drukte.isEmpty ? "Maakt niet uit" : a.drukte)
- Landen die de gebruiker al heeft bezocht: \(visitedNames.isEmpty ? "geen opgegeven" : visitedNames)
- Landen die de gebruiker NIET wil zien in de top 3: \(excludedNames.isEmpty ? "geen opgegeven" : excludedNames)

Geef op basis van dit profiel een top 3 van vakantiebestemmingen in het gevraagde JSON-formaat.
"""
    }
}
