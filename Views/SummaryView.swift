import SwiftUI

struct SummaryView: View {
    @ObservedObject var viewModel: QuizViewModel
    let onFind: () -> Void
    let onEdit: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button(action: onEdit) {
                    HStack(spacing: 4) {
                        Image(systemName: "pencil")
                        Text("Pas aan")
                    }
                    .font(.subheadline)
                    .foregroundColor(Color(hex: "#FF6B35"))
                }

                Spacer()

                Text("Jouw profiel")
                    .font(.headline)

                Spacer()

                // Balans spacer
                Color.clear.frame(width: 70)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)

            Divider()

            ScrollView {
                VStack(spacing: 0) {
                    summarySection(icon: "person.2", title: "Reisgezelschap") {
                        summaryRow("Met wie", viewModel.answers.reisgezelschap)
                        if viewModel.answers.reisgezelschap != "Alleen" {
                            summaryRow("Kinderen mee", viewModel.answers.kinderenMee ? "Ja" : "Nee")
                        }
                        summaryRow("Beperkte mobiliteit", viewModel.answers.beperkeMobiliteit ? "Ja" : "Nee")
                    }

                    summarySection(icon: "calendar", title: "Reisduur & timing") {
                        summaryRow("Duur", viewModel.answers.reisduur)
                        summaryRow("Periode", viewModel.answers.vertrekperiode)
                        summaryRow("Flexibele data", viewModel.answers.flexibeleData ? "Ja" : "Nee")
                    }

                    summarySection(icon: "eurosign.circle", title: "Budget") {
                        summaryRow("Budget p.p.", "€\(Int(viewModel.answers.budgetPerPersoon))")
                        summaryRow("Accommodatie", viewModel.answers.accommodatieTypes.joined(separator: ", "))
                    }

                    summarySection(icon: "airplane", title: "Vervoer") {
                        summaryRow("Vervoer", viewModel.answers.vervoerTypes.joined(separator: ", "))
                        summaryRow("Max reistijd", viewModel.answers.maxReistijd)
                        let dp = viewModel.answers.vertrekVanafWoonplaats
                            ? viewModel.answers.departureCity
                            : viewModel.answers.alternativeDeparture
                        summaryRow("Vertrekpunt", dp.isEmpty ? "Niet ingevuld" : dp)
                    }

                    summarySection(icon: "sun.max", title: "Klimaat & natuur") {
                        summaryRow("Temperatuur", "\(Int(viewModel.answers.gewensteTemperatuur))°C")
                        summaryRow("Landschap", viewModel.answers.landschapTypes.joined(separator: ", "))
                        summaryRow("Zon vereist", viewModel.answers.zonVereist ? "Ja" : "Nee")
                    }

                    summarySection(icon: "star", title: "Vakantie-stijl") {
                        summaryRow("Vakantievorm", viewModel.answers.vacationStyle.rawValue)
                        summaryRow("Activiteiten", viewModel.answers.vakantieStijlen.joined(separator: ", "))
                    }

                    summarySection(icon: "house", title: "Accommodatie") {
                        summaryRow("Voorkeur", viewModel.answers.verblijfsvoorkeur)
                        summaryRow("Zwembad", viewModel.answers.zwembadGewenst ? "Gewenst" : "Niet nodig")
                        summaryRow("Huisdier mee", viewModel.answers.huisdierMee ? "Ja" : "Nee")
                    }

                    summarySection(icon: "globe", title: "Bestemming") {
                        summaryRow("Regio", viewModel.answers.voorkeurRegio.isEmpty ? "Geen voorkeur" : viewModel.answers.voorkeurRegio.joined(separator: ", "))
                        if viewModel.answers.vermijdBezochtebestemmingen {
                            summaryRow("Vermijd", viewModel.answers.bezochteCountries.isEmpty ? "Al bezochte landen" : viewModel.answers.bezochteCountries)
                        }
                        summaryRow("Drukte", viewModel.answers.drukte)
                    }

                    summarySection(icon: "suitcase", title: "Reiservaring") {
                        summaryRow("✅ Al bezocht", countryPreview(viewModel.answers.visitedCountries))
                        summaryRow("❌ Niet tonen", countryPreview(viewModel.answers.excludedCountries))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 120)
            }

            // CTA
            VStack {
                Button(action: {
                    Task {
                        await viewModel.fetchDestinations()
                        onFind()
                    }
                }) {
                    HStack {
                        Image(systemName: "airplane.departure")
                        Text("Vind mijn vakantie ✈️")
                            .fontWeight(.semibold)
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#FF6B35"), Color(hex: "#FF3A8C")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .background(Color(.systemBackground).opacity(0.95))
        }
    }

    @ViewBuilder
    private func summarySection<Content: View>(icon: String, title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundColor(Color(hex: "#FF6B35"))
                    .font(.subheadline)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(hex: "#FF6B35"))
            }
            .padding(.top, 16)

            VStack(spacing: 0) {
                content()
            }
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
    }

    @ViewBuilder
    private func summaryRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value.isEmpty ? "–" : value)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)

        Divider().padding(.leading, 14)
    }

    private func countryPreview(_ codes: Set<String>) -> String {
        guard !codes.isEmpty else { return "Geen opgegeven" }
        let names = codes.compactMap { Country.name(for: $0) }.sorted()
        let preview = names.prefix(3).joined(separator: ", ")
        let extra = names.count > 3 ? " +\(names.count - 3)" : ""
        return preview + extra
    }
}
