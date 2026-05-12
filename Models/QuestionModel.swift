import Foundation

// MARK: - Quiz Answers (alle gebruikerskeuzes)

struct QuizAnswers {
    // Stap 1 — Reisgezelschap
    var reisgezelschap: String = ""
    var kinderenMee: Bool = false
    var beperkeMobiliteit: Bool = false

    // Stap 2 — Reisduur & timing
    var reisduur: String = ""
    var vertrekperiode: String = ""
    var flexibeleData: Bool = false

    // Stap 3 — Budget
    var budgetPerPersoon: Double = 1500
    var accommodatieTypes: Set<String> = []

    // Stap 4 — Vervoer
    var vervoerTypes: Set<String> = []
    var departureCity: String = ""
    var vertrekVanafWoonplaats: Bool = true
    var alternativeDeparture: String = ""
    var maxReistijd: String = ""
    var vertrekpunt: String = ""  // legacy, niet meer gebruikt in UI

    // Stap 5 — Klimaat & natuur
    var gewensteTemperatuur: Double = 25
    var landschapTypes: Set<String> = []
    var zonVereist: Bool = false

    // Stap 6 — Vakantie-stijl
    var vacationStyle: VacationStyle = .surprise
    var vakantieStijlen: Set<String> = []

    // Stap 7 — Accommodatievoorkeuren
    var verblijfsvoorkeur: String = ""
    var zwembadGewenst: Bool = false
    var huisdierMee: Bool = false

    // Stap 8 — Bestemming
    var voorkeurRegio: Set<String> = []
    var vermijdBezochtebestemmingen: Bool = false
    var bezochteCountries: String = ""
    var drukte: String = ""

    // Stap 9 — Reiservaring
    var visitedCountries: Set<String> = []   // ISO-codes van bezochte landen
    var excludedCountries: Set<String> = []  // ISO-codes van uit te sluiten landen
}

// MARK: - VacationStyle enum

enum VacationStyle: String, CaseIterable {
    case stayPut  = "Op één plek"
    case baseCamp = "Uitvalsbasis met dagtrips"
    case roadTrip = "Rondreis"
    case surprise = "Verrás me"

    var icon: String {
        switch self {
        case .stayPut:  return "umbrella.beach.umbrella"
        case .baseCamp: return "mappin.and.ellipse"
        case .roadTrip: return "arrow.triangle.turn.up.right.diamond"
        case .surprise: return "questionmark.circle"
        }
    }

    var subtitle: String {
        switch self {
        case .stayPut:  return "Uitpakken, ontspannen, elke dag hetzelfde strand"
        case .baseCamp: return "Één uitvalsbasis, maar elke dag iets anders verkennen"
        case .roadTrip: return "Elke paar dagen verder, veel variatie en nieuwe plekken"
        case .surprise: return "Verrás me maar op basis van mijn profiel"
        }
    }
}

// MARK: - Option models

struct SelectionOption: Identifiable, Hashable {
    let id = UUID()
    let emoji: String
    let label: String
}

// MARK: - Quiz step definitions

enum QuizStep: Int, CaseIterable {
    case reisgezelschap = 0
    case reisduur
    case budget
    case vervoer
    case klimaat
    case stijl
    case accommodatie
    case bestemming
    case reiservaring

    var title: String {
        switch self {
        case .reisgezelschap: return "Reisgezelschap"
        case .reisduur: return "Reisduur & timing"
        case .budget: return "Budget"
        case .vervoer: return "Vervoer"
        case .klimaat: return "Klimaat & natuur"
        case .stijl: return "Vakantie-stijl"
        case .accommodatie: return "Accommodatie"
        case .bestemming: return "Bestemming"
        case .reiservaring: return "Reiservaring"
        }
    }

    var icon: String {
        switch self {
        case .reisgezelschap: return "person.2"
        case .reisduur: return "calendar"
        case .budget: return "eurosign.circle"
        case .vervoer: return "airplane"
        case .klimaat: return "sun.max"
        case .stijl: return "star"
        case .accommodatie: return "house"
        case .bestemming: return "globe"
        case .reiservaring: return "suitcase"
        }
    }
}

// MARK: - Static option lists

struct QuizOptions {
    static let reisgezelschap: [SelectionOption] = [
        SelectionOption(emoji: "👤", label: "Alleen"),
        SelectionOption(emoji: "💑", label: "Met partner"),
        SelectionOption(emoji: "👨‍👩‍👧", label: "Met gezin"),
        SelectionOption(emoji: "👫", label: "Met vrienden")
    ]

    static let reisduur = ["Weekend (2-3 dgn)", "Kort (4-7 dgn)", "Langer (8-14 dgn)", "3+ weken"]

    static let maanden = ["Januari", "Februari", "Maart", "April", "Mei", "Juni",
                          "Juli", "Augustus", "September", "Oktober", "November", "December", "Flexibel"]

    static let accommodatieTypes: [SelectionOption] = [
        SelectionOption(emoji: "🏕️", label: "Camping / glamping"),
        SelectionOption(emoji: "🏠", label: "Vakantiehuis / appartement"),
        SelectionOption(emoji: "🏨", label: "Hotel (2-3 ster)"),
        SelectionOption(emoji: "✨", label: "Hotel (4-5 ster)"),
        SelectionOption(emoji: "🛳️", label: "Cruise")
    ]

    static let vervoerTypes: [SelectionOption] = [
        SelectionOption(emoji: "✈️", label: "Vliegtuig"),
        SelectionOption(emoji: "🚂", label: "Trein"),
        SelectionOption(emoji: "🚗", label: "Auto / camper"),
        SelectionOption(emoji: "🛳️", label: "Boot")
    ]

    static let maxReistijd = ["<3u", "3-6u", "6-12u", ">12u"]

    static let landschapTypes: [SelectionOption] = [
        SelectionOption(emoji: "🏖️", label: "Strand & zee"),
        SelectionOption(emoji: "🏔️", label: "Bergen"),
        SelectionOption(emoji: "🌳", label: "Natuur & jungle"),
        SelectionOption(emoji: "🏙️", label: "Stad"),
        SelectionOption(emoji: "🌾", label: "Platteland")
    ]

    static let vakantieStijlen: [SelectionOption] = [
        SelectionOption(emoji: "😴", label: "Rust & ontspanning"),
        SelectionOption(emoji: "🏄", label: "Avontuur & sport"),
        SelectionOption(emoji: "🏛️", label: "Cultuur & geschiedenis"),
        SelectionOption(emoji: "🍷", label: "Eten & drinken"),
        SelectionOption(emoji: "🎶", label: "Nachtleven & festivals"),
        SelectionOption(emoji: "🛍️", label: "Winkelen"),
        SelectionOption(emoji: "💆", label: "Wellness & spa"),
        SelectionOption(emoji: "🗺️", label: "Rondreizen")
    ]

    static let verblijfsvoorkeur: [SelectionOption] = [
        SelectionOption(emoji: "🤷", label: "Geen voorkeur"),
        SelectionOption(emoji: "🏠", label: "Appartement/huis (privacy)"),
        SelectionOption(emoji: "🏨", label: "Hotel (service)"),
        SelectionOption(emoji: "⛺", label: "Camping / outdoors")
    ]

    static let regios: [SelectionOption] = [
        SelectionOption(emoji: "🌍", label: "Europa"),
        SelectionOption(emoji: "🌎", label: "Noord/Midden-Amerika"),
        SelectionOption(emoji: "🌎", label: "Zuid-Amerika"),
        SelectionOption(emoji: "🌏", label: "Azië"),
        SelectionOption(emoji: "🌍", label: "Afrika"),
        SelectionOption(emoji: "🌏", label: "Oceanië"),
        SelectionOption(emoji: "🗺️", label: "Geen voorkeur")
    ]

    static let drukte = ["Rustig", "Maakt niet uit", "Juist gezellig"]
}
