import Foundation

struct DestinationResult: Identifiable, Codable {
    var id: Int { rank }
    let rank: Int
    let country: String
    let city_or_region: String
    let tagline: String
    let reasons: [String]
    let estimated_budget_pp: String
    let climate_in_period: String
    let best_for: String
    let isRevisit: Bool
    let revisitReason: String?
    let travel_time_from_departure: String?  // bijv. "±9 uur rijden"
    let route_stops: [String]?               // bijv. ["Bilbao", "Santander", "San Sebastián"]

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        rank                       = try c.decode(Int.self, forKey: .rank)
        country                    = try c.decode(String.self, forKey: .country)
        city_or_region             = try c.decode(String.self, forKey: .city_or_region)
        tagline                    = try c.decode(String.self, forKey: .tagline)
        reasons                    = try c.decode([String].self, forKey: .reasons)
        estimated_budget_pp        = try c.decode(String.self, forKey: .estimated_budget_pp)
        climate_in_period          = try c.decode(String.self, forKey: .climate_in_period)
        best_for                   = try c.decode(String.self, forKey: .best_for)
        isRevisit                  = (try? c.decode(Bool.self, forKey: .isRevisit)) ?? false
        revisitReason              = try? c.decode(String.self, forKey: .revisitReason)
        travel_time_from_departure = try? c.decode(String.self, forKey: .travel_time_from_departure)
        route_stops                = try? c.decode([String].self, forKey: .route_stops)
    }
}

struct DestinationsResponse: Codable {
    let destinations: [DestinationResult]
}
