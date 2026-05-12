import Foundation

struct Country: Identifiable, Hashable {
    let id: String      // ISO 3166-1 alpha-2 code, bijv. "NL"
    let name: String    // Nederlandse landnaam
    let flag: String    // Emoji vlag
    let region: String  // "Europa", "Azië", etc.
}

// MARK: - Static country list (80+ landen)

extension Country {
    static let all: [Country] = [
        // Europa
        Country(id: "AL", name: "Albanië", flag: "🇦🇱", region: "Europa"),
        Country(id: "AT", name: "Oostenrijk", flag: "🇦🇹", region: "Europa"),
        Country(id: "BE", name: "België", flag: "🇧🇪", region: "Europa"),
        Country(id: "BA", name: "Bosnië-Herzegovina", flag: "🇧🇦", region: "Europa"),
        Country(id: "BG", name: "Bulgarije", flag: "🇧🇬", region: "Europa"),
        Country(id: "HR", name: "Kroatië", flag: "🇭🇷", region: "Europa"),
        Country(id: "CY", name: "Cyprus", flag: "🇨🇾", region: "Europa"),
        Country(id: "CZ", name: "Tsjechië", flag: "🇨🇿", region: "Europa"),
        Country(id: "DK", name: "Denemarken", flag: "🇩🇰", region: "Europa"),
        Country(id: "EE", name: "Estland", flag: "🇪🇪", region: "Europa"),
        Country(id: "FI", name: "Finland", flag: "🇫🇮", region: "Europa"),
        Country(id: "FR", name: "Frankrijk", flag: "🇫🇷", region: "Europa"),
        Country(id: "DE", name: "Duitsland", flag: "🇩🇪", region: "Europa"),
        Country(id: "GR", name: "Griekenland", flag: "🇬🇷", region: "Europa"),
        Country(id: "HU", name: "Hongarije", flag: "🇭🇺", region: "Europa"),
        Country(id: "IS", name: "IJsland", flag: "🇮🇸", region: "Europa"),
        Country(id: "IE", name: "Ierland", flag: "🇮🇪", region: "Europa"),
        Country(id: "IT", name: "Italië", flag: "🇮🇹", region: "Europa"),
        Country(id: "LV", name: "Letland", flag: "🇱🇻", region: "Europa"),
        Country(id: "LT", name: "Litouwen", flag: "🇱🇹", region: "Europa"),
        Country(id: "LU", name: "Luxemburg", flag: "🇱🇺", region: "Europa"),
        Country(id: "MT", name: "Malta", flag: "🇲🇹", region: "Europa"),
        Country(id: "ME", name: "Montenegro", flag: "🇲🇪", region: "Europa"),
        Country(id: "NL", name: "Nederland", flag: "🇳🇱", region: "Europa"),
        Country(id: "MK", name: "Noord-Macedonië", flag: "🇲🇰", region: "Europa"),
        Country(id: "NO", name: "Noorwegen", flag: "🇳🇴", region: "Europa"),
        Country(id: "PL", name: "Polen", flag: "🇵🇱", region: "Europa"),
        Country(id: "PT", name: "Portugal", flag: "🇵🇹", region: "Europa"),
        Country(id: "RO", name: "Roemenië", flag: "🇷🇴", region: "Europa"),
        Country(id: "RS", name: "Servië", flag: "🇷🇸", region: "Europa"),
        Country(id: "SK", name: "Slowakije", flag: "🇸🇰", region: "Europa"),
        Country(id: "SI", name: "Slovenië", flag: "🇸🇮", region: "Europa"),
        Country(id: "ES", name: "Spanje", flag: "🇪🇸", region: "Europa"),
        Country(id: "SE", name: "Zweden", flag: "🇸🇪", region: "Europa"),
        Country(id: "CH", name: "Zwitserland", flag: "🇨🇭", region: "Europa"),
        Country(id: "TR", name: "Turkije", flag: "🇹🇷", region: "Europa"),
        Country(id: "GB", name: "Verenigd Koninkrijk", flag: "🇬🇧", region: "Europa"),

        // Noord-Amerika
        Country(id: "CA", name: "Canada", flag: "🇨🇦", region: "Noord-Amerika"),
        Country(id: "MX", name: "Mexico", flag: "🇲🇽", region: "Noord-Amerika"),
        Country(id: "US", name: "Verenigde Staten", flag: "🇺🇸", region: "Noord-Amerika"),
        Country(id: "CU", name: "Cuba", flag: "🇨🇺", region: "Noord-Amerika"),
        Country(id: "DO", name: "Dominicaanse Republiek", flag: "🇩🇴", region: "Noord-Amerika"),
        Country(id: "JM", name: "Jamaica", flag: "🇯🇲", region: "Noord-Amerika"),
        Country(id: "CR", name: "Costa Rica", flag: "🇨🇷", region: "Noord-Amerika"),
        Country(id: "PA", name: "Panama", flag: "🇵🇦", region: "Noord-Amerika"),

        // Zuid-Amerika
        Country(id: "AR", name: "Argentinië", flag: "🇦🇷", region: "Zuid-Amerika"),
        Country(id: "BO", name: "Bolivia", flag: "🇧🇴", region: "Zuid-Amerika"),
        Country(id: "BR", name: "Brazilië", flag: "🇧🇷", region: "Zuid-Amerika"),
        Country(id: "CL", name: "Chili", flag: "🇨🇱", region: "Zuid-Amerika"),
        Country(id: "CO", name: "Colombia", flag: "🇨🇴", region: "Zuid-Amerika"),
        Country(id: "EC", name: "Ecuador", flag: "🇪🇨", region: "Zuid-Amerika"),
        Country(id: "PY", name: "Paraguay", flag: "🇵🇾", region: "Zuid-Amerika"),
        Country(id: "PE", name: "Peru", flag: "🇵🇪", region: "Zuid-Amerika"),
        Country(id: "UY", name: "Uruguay", flag: "🇺🇾", region: "Zuid-Amerika"),

        // Azië
        Country(id: "BD", name: "Bangladesh", flag: "🇧🇩", region: "Azië"),
        Country(id: "KH", name: "Cambodja", flag: "🇰🇭", region: "Azië"),
        Country(id: "CN", name: "China", flag: "🇨🇳", region: "Azië"),
        Country(id: "IN", name: "India", flag: "🇮🇳", region: "Azië"),
        Country(id: "ID", name: "Indonesië", flag: "🇮🇩", region: "Azië"),
        Country(id: "JP", name: "Japan", flag: "🇯🇵", region: "Azië"),
        Country(id: "LA", name: "Laos", flag: "🇱🇦", region: "Azië"),
        Country(id: "MY", name: "Maleisië", flag: "🇲🇾", region: "Azië"),
        Country(id: "MV", name: "Malediven", flag: "🇲🇻", region: "Azië"),
        Country(id: "MN", name: "Mongolië", flag: "🇲🇳", region: "Azië"),
        Country(id: "MM", name: "Myanmar", flag: "🇲🇲", region: "Azië"),
        Country(id: "NP", name: "Nepal", flag: "🇳🇵", region: "Azië"),
        Country(id: "PH", name: "Filipijnen", flag: "🇵🇭", region: "Azië"),
        Country(id: "SG", name: "Singapore", flag: "🇸🇬", region: "Azië"),
        Country(id: "LK", name: "Sri Lanka", flag: "🇱🇰", region: "Azië"),
        Country(id: "TW", name: "Taiwan", flag: "🇹🇼", region: "Azië"),
        Country(id: "TH", name: "Thailand", flag: "🇹🇭", region: "Azië"),
        Country(id: "VN", name: "Vietnam", flag: "🇻🇳", region: "Azië"),
        Country(id: "KR", name: "Zuid-Korea", flag: "🇰🇷", region: "Azië"),

        // Midden-Oosten
        Country(id: "EG", name: "Egypte", flag: "🇪🇬", region: "Midden-Oosten"),
        Country(id: "IL", name: "Israël", flag: "🇮🇱", region: "Midden-Oosten"),
        Country(id: "JO", name: "Jordanië", flag: "🇯🇴", region: "Midden-Oosten"),
        Country(id: "KW", name: "Koeweit", flag: "🇰🇼", region: "Midden-Oosten"),
        Country(id: "OM", name: "Oman", flag: "🇴🇲", region: "Midden-Oosten"),
        Country(id: "QA", name: "Qatar", flag: "🇶🇦", region: "Midden-Oosten"),
        Country(id: "SA", name: "Saudi-Arabië", flag: "🇸🇦", region: "Midden-Oosten"),
        Country(id: "AE", name: "Verenigde Arabische Emiraten", flag: "🇦🇪", region: "Midden-Oosten"),

        // Afrika
        Country(id: "DZ", name: "Algerije", flag: "🇩🇿", region: "Afrika"),
        Country(id: "ET", name: "Ethiopië", flag: "🇪🇹", region: "Afrika"),
        Country(id: "GH", name: "Ghana", flag: "🇬🇭", region: "Afrika"),
        Country(id: "KE", name: "Kenia", flag: "🇰🇪", region: "Afrika"),
        Country(id: "MA", name: "Marokko", flag: "🇲🇦", region: "Afrika"),
        Country(id: "MU", name: "Mauritius", flag: "🇲🇺", region: "Afrika"),
        Country(id: "MZ", name: "Mozambique", flag: "🇲🇿", region: "Afrika"),
        Country(id: "NA", name: "Namibië", flag: "🇳🇦", region: "Afrika"),
        Country(id: "RE", name: "Réunion", flag: "🇷🇪", region: "Afrika"),
        Country(id: "RW", name: "Rwanda", flag: "🇷🇼", region: "Afrika"),
        Country(id: "SC", name: "Seychellen", flag: "🇸🇨", region: "Afrika"),
        Country(id: "ZA", name: "Zuid-Afrika", flag: "🇿🇦", region: "Afrika"),
        Country(id: "TZ", name: "Tanzania", flag: "🇹🇿", region: "Afrika"),
        Country(id: "TN", name: "Tunesië", flag: "🇹🇳", region: "Afrika"),
        Country(id: "UG", name: "Oeganda", flag: "🇺🇬", region: "Afrika"),
        Country(id: "ZM", name: "Zambia", flag: "🇿🇲", region: "Afrika"),

        // Oceanië
        Country(id: "AU", name: "Australië", flag: "🇦🇺", region: "Oceanië"),
        Country(id: "FJ", name: "Fiji", flag: "🇫🇯", region: "Oceanië"),
        Country(id: "NZ", name: "Nieuw-Zeeland", flag: "🇳🇿", region: "Oceanië"),
        Country(id: "PF", name: "Frans-Polynesië", flag: "🇵🇫", region: "Oceanië"),
    ]

    /// Opzoeken van landnaam via ISO-code
    static func name(for id: String) -> String {
        all.first { $0.id == id }?.name ?? id
    }

    /// Gesorteerd alfabetisch, maar geselecteerde landen staan bovenaan
    static func sorted(pinning selected: Set<String>) -> [Country] {
        let pinned = all.filter { selected.contains($0.id) }.sorted { $0.name < $1.name }
        let rest   = all.filter { !selected.contains($0.id) }.sorted { $0.name < $1.name }
        return pinned + rest
    }

    /// Gefilterd op zoekterm
    static func filtered(by query: String) -> [Country] {
        guard !query.isEmpty else { return all }
        let q = query.lowercased()
        return all.filter { $0.name.lowercased().contains(q) || $0.region.lowercased().contains(q) }
    }
}
