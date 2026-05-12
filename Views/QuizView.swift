import SwiftUI

struct QuizView: View {
    @ObservedObject var viewModel: QuizViewModel
    let onComplete: () -> Void
    let onBack: () -> Void

    private let totalSteps = QuizStep.allCases.count

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button(action: {
                    if viewModel.currentStep == 0 {
                        onBack()
                    } else {
                        withAnimation(.easeInOut) {
                            viewModel.currentStep -= 1
                        }
                    }
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(Color(hex: "#FF6B35"))
                }

                Spacer()

                Text(QuizStep(rawValue: viewModel.currentStep)?.title ?? "")
                    .font(.headline)
                    .foregroundColor(.primary)

                Spacer()

                Text("\(viewModel.currentStep + 1)/\(totalSteps)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            // Voortgangsbalk
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.secondary.opacity(0.2))
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "#FF6B35"), Color(hex: "#FF3A8C")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: geo.size.width * CGFloat(viewModel.currentStep + 1) / CGFloat(totalSteps),
                            height: 6
                        )
                        .animation(.easeInOut, value: viewModel.currentStep)
                }
            }
            .frame(height: 6)
            .padding(.horizontal, 20)
            .padding(.top, 12)

            // Stap-inhoud
            TabView(selection: $viewModel.currentStep) {
                ForEach(QuizStep.allCases, id: \.rawValue) { step in
                    ScrollView {
                        stepView(for: step)
                            .padding(.horizontal, 20)
                            .padding(.top, 24)
                            .padding(.bottom, 100)
                    }
                    .tag(step.rawValue)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: viewModel.currentStep)

            // Doorgaan-knop
            VStack {
                Button(action: {
                    if viewModel.currentStep < totalSteps - 1 {
                        withAnimation(.easeInOut) {
                            viewModel.currentStep += 1
                        }
                    } else {
                        onComplete()
                    }
                }) {
                    Text(viewModel.currentStep < totalSteps - 1 ? "Volgende →" : "Bekijk samenvatting")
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
    private func stepView(for step: QuizStep) -> some View {
        switch step {
        case .reisgezelschap:
            Step1View(answers: $viewModel.answers)
        case .reisduur:
            Step2View(answers: $viewModel.answers)
        case .budget:
            Step3View(answers: $viewModel.answers)
        case .vervoer:
            Step4View(answers: $viewModel.answers)
        case .klimaat:
            Step5View(answers: $viewModel.answers)
        case .stijl:
            Step6View(answers: $viewModel.answers)
        case .accommodatie:
            Step7View(answers: $viewModel.answers)
        case .bestemming:
            Step8View(answers: $viewModel.answers)
        case .reiservaring:
            Step9View(answers: $viewModel.answers)
        }
    }
}

// MARK: - Stap 1: Reisgezelschap

struct Step1View: View {
    @Binding var answers: QuizAnswers

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            QuizSectionTitle(icon: "person.2", title: "Met wie ga je op vakantie?")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(QuizOptions.reisgezelschap) { option in
                    OptionCard(
                        emoji: option.emoji,
                        label: option.label,
                        isSelected: answers.reisgezelschap == option.label
                    ) {
                        answers.reisgezelschap = option.label
                    }
                }
            }

            if answers.reisgezelschap != "Alleen" && !answers.reisgezelschap.isEmpty {
                Divider()
                Toggle("Zijn er kinderen mee?", isOn: $answers.kinderenMee)
                    .tint(Color(hex: "#FF6B35"))
            }

            Divider()
            Toggle("Beperkte mobiliteit aanwezig?", isOn: $answers.beperkeMobiliteit)
                .tint(Color(hex: "#FF6B35"))
        }
    }
}

// MARK: - Stap 2: Reisduur & timing

struct Step2View: View {
    @Binding var answers: QuizAnswers

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            QuizSectionTitle(icon: "calendar", title: "Hoe lang wil je weg?")

            Picker("Reisduur", selection: $answers.reisduur) {
                ForEach(QuizOptions.reisduur, id: \.self) { option in
                    Text(option).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .onAppear {
                if answers.reisduur.isEmpty { answers.reisduur = QuizOptions.reisduur[1] }
            }

            Divider()

            QuizSectionTitle(icon: "airplane.departure", title: "Wanneer wil je vertrekken?")

            Picker("Vertrekperiode", selection: $answers.vertrekperiode) {
                ForEach(QuizOptions.maanden, id: \.self) { maand in
                    Text(maand).tag(maand)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 120)
            .clipped()
            .onAppear {
                if answers.vertrekperiode.isEmpty { answers.vertrekperiode = "Flexibel" }
            }

            Divider()
            Toggle("Zijn je datums flexibel?", isOn: $answers.flexibeleData)
                .tint(Color(hex: "#FF6B35"))
        }
    }
}

// MARK: - Stap 3: Budget

struct Step3View: View {
    @Binding var answers: QuizAnswers

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            QuizSectionTitle(icon: "eurosign.circle", title: "Budget per persoon")

            VStack(spacing: 8) {
                HStack {
                    Text("€\(Int(answers.budgetPerPersoon))")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#FF6B35"))
                    Spacer()
                    Text("per persoon")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Slider(value: $answers.budgetPerPersoon, in: 200...5000, step: 100)
                    .tint(Color(hex: "#FF6B35"))

                HStack {
                    Text("€200")
                    Spacer()
                    Text("€5.000")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }

            Divider()

            QuizSectionTitle(icon: "bed.double", title: "Gewenste accommodatie")
            Text("Meerdere selecties mogelijk")
                .font(.caption)
                .foregroundColor(.secondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(QuizOptions.accommodatieTypes) { option in
                    OptionCard(
                        emoji: option.emoji,
                        label: option.label,
                        isSelected: answers.accommodatieTypes.contains(option.label)
                    ) {
                        if answers.accommodatieTypes.contains(option.label) {
                            answers.accommodatieTypes.remove(option.label)
                        } else {
                            answers.accommodatieTypes.insert(option.label)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Stap 4: Vervoer

struct Step4View: View {
    @Binding var answers: QuizAnswers

    private var needsDepartureCity: Bool {
        answers.vervoerTypes.contains("Auto / camper") || answers.vervoerTypes.contains("Trein")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            QuizSectionTitle(icon: "airplane", title: "Hoe wil je reizen?")
            Text("Meerdere selecties mogelijk")
                .font(.caption)
                .foregroundColor(.secondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(QuizOptions.vervoerTypes) { option in
                    OptionCard(
                        emoji: option.emoji,
                        label: option.label,
                        isSelected: answers.vervoerTypes.contains(option.label)
                    ) {
                        if answers.vervoerTypes.contains(option.label) {
                            answers.vervoerTypes.remove(option.label)
                        } else {
                            answers.vervoerTypes.insert(option.label)
                        }
                    }
                }
            }

            Divider()

            // Vertrekpunt sectie
            VStack(alignment: .leading, spacing: 14) {
                QuizSectionTitle(icon: "mappin.circle", title: "Vertrekpunt")

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Woonplaats / vertrekpunt")
                            .font(.subheadline)
                        if needsDepartureCity {
                            Text("(vereist)")
                                .font(.caption2)
                                .foregroundColor(answers.departureCity.isEmpty ? .red : .green)
                        }
                    }
                    TextField("bijv. Groningen, Amsterdam, Brussel", text: $answers.departureCity)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                }

                Toggle("Vertrek je vanuit je woonplaats?", isOn: $answers.vertrekVanafWoonplaats)
                    .tint(Color(hex: "#FF6B35"))

                if !answers.vertrekVanafWoonplaats {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Alternatief vertrekpunt")
                            .font(.subheadline)
                        TextField("bijv. Schiphol, Eindhoven Airport", text: $answers.alternativeDeparture)
                            .textFieldStyle(.roundedBorder)
                            .autocorrectionDisabled()
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .animation(.easeInOut(duration: 0.25), value: answers.vertrekVanafWoonplaats)

            Divider()

            QuizSectionTitle(icon: "clock", title: "Max reistijd (deur tot deur)")

            Picker("Max reistijd", selection: $answers.maxReistijd) {
                ForEach(QuizOptions.maxReistijd, id: \.self) { opt in
                    Text(opt).tag(opt)
                }
            }
            .pickerStyle(.segmented)
            .onAppear {
                if answers.maxReistijd.isEmpty { answers.maxReistijd = "3-6u" }
            }
        }
    }
}

// MARK: - Stap 5: Klimaat & natuur

struct Step5View: View {
    @Binding var answers: QuizAnswers

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            QuizSectionTitle(icon: "thermometer.sun", title: "Gewenste temperatuur overdag")

            VStack(spacing: 8) {
                HStack {
                    Text("\(Int(answers.gewensteTemperatuur))°C")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#FF6B35"))
                    Spacer()
                }

                Slider(value: $answers.gewensteTemperatuur, in: 5...45, step: 1)
                    .tint(Color(hex: "#FF6B35"))

                HStack {
                    Text("5°C ❄️")
                    Spacer()
                    Text("🔥 45°C")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }

            Divider()

            QuizSectionTitle(icon: "mountain.2", title: "Wat voor landschap?")
            Text("Meerdere selecties mogelijk")
                .font(.caption)
                .foregroundColor(.secondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(QuizOptions.landschapTypes) { option in
                    OptionCard(
                        emoji: option.emoji,
                        label: option.label,
                        isSelected: answers.landschapTypes.contains(option.label)
                    ) {
                        if answers.landschapTypes.contains(option.label) {
                            answers.landschapTypes.remove(option.label)
                        } else {
                            answers.landschapTypes.insert(option.label)
                        }
                    }
                }
            }

            Divider()
            Toggle("Zon en warm weer is een vereiste", isOn: $answers.zonVereist)
                .tint(Color(hex: "#FF6B35"))
        }
    }
}

// MARK: - VacationStyle Card

struct VacationStyleCard: View {
    let style: VacationStyle
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                Image(systemName: style.icon)
                    .font(.system(size: 26, weight: .medium))
                    .foregroundColor(isSelected ? Color(hex: "#FF6B35") : .secondary)
                    .frame(width: 36)

                VStack(alignment: .leading, spacing: 3) {
                    Text(style.rawValue)
                        .font(.system(.body, design: .rounded).weight(.semibold))
                        .foregroundColor(isSelected ? Color(hex: "#FF6B35") : .primary)
                    Text(style.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color(hex: "#FF6B35"))
                        .imageScale(.large)
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected
                          ? Color(hex: "#FF6B35").opacity(0.1)
                          : Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isSelected ? Color(hex: "#FF6B35") : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: isSelected)
    }
}

// MARK: - Stap 6: Vakantie-stijl

struct Step6View: View {
    @Binding var answers: QuizAnswers

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {

            // -- Vakantievorm
            QuizSectionTitle(icon: "map", title: "Hoe wil je je vakantie invullen?")

            VStack(spacing: 10) {
                ForEach(VacationStyle.allCases, id: \.self) { style in
                    VacationStyleCard(
                        style: style,
                        isSelected: answers.vacationStyle == style
                    ) {
                        answers.vacationStyle = style
                    }
                }
            }

            Divider()

            // -- Vakantie-activiteiten
            QuizSectionTitle(icon: "star", title: "Wat is het doel van je vakantie?")
            Text("Kies maximaal 3")
                .font(.caption)
                .foregroundColor(.secondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(QuizOptions.vakantieStijlen) { option in
                    let isSelected = answers.vakantieStijlen.contains(option.label)
                    OptionCard(
                        emoji: option.emoji,
                        label: option.label,
                        isSelected: isSelected
                    ) {
                        if isSelected {
                            answers.vakantieStijlen.remove(option.label)
                        } else if answers.vakantieStijlen.count < 3 {
                            answers.vakantieStijlen.insert(option.label)
                        }
                    }
                }
            }
        }
    }
}

struct Step7View: View {
    @Binding var answers: QuizAnswers

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            QuizSectionTitle(icon: "house", title: "Voorkeur type verblijf")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(QuizOptions.verblijfsvoorkeur) { option in
                    OptionCard(
                        emoji: option.emoji,
                        label: option.label,
                        isSelected: answers.verblijfsvoorkeur == option.label
                    ) {
                        answers.verblijfsvoorkeur = option.label
                    }
                }
            }

            Divider()

            Toggle("Zwembad gewenst", isOn: $answers.zwembadGewenst)
                .tint(Color(hex: "#FF6B35"))

            Toggle("Huisdier gaat mee", isOn: $answers.huisdierMee)
                .tint(Color(hex: "#FF6B35"))
        }
    }
}

// MARK: - Stap 8: Bestemming

struct Step8View: View {
    @Binding var answers: QuizAnswers

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            QuizSectionTitle(icon: "globe", title: "Voorkeur voor een regio?")
            Text("Meerdere selecties mogelijk")
                .font(.caption)
                .foregroundColor(.secondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(QuizOptions.regios) { option in
                    OptionCard(
                        emoji: option.emoji,
                        label: option.label,
                        isSelected: answers.voorkeurRegio.contains(option.label)
                    ) {
                        if answers.voorkeurRegio.contains(option.label) {
                            answers.voorkeurRegio.remove(option.label)
                        } else {
                            answers.voorkeurRegio.insert(option.label)
                        }
                    }
                }
            }

            Divider()

            Toggle("Vermijd al bezochte bestemmingen", isOn: $answers.vermijdBezochtebestemmingen)
                .tint(Color(hex: "#FF6B35"))

            if answers.vermijdBezochtebestemmingen {
                TextField("Welke landen al bezocht? (optioneel)", text: $answers.bezochteCountries)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
            }

            Divider()

            QuizSectionTitle(icon: "person.3", title: "Drukte van toeristen?")

            Picker("Drukte", selection: $answers.drukte) {
                ForEach(QuizOptions.drukte, id: \.self) { opt in
                    Text(opt).tag(opt)
                }
            }
            .pickerStyle(.segmented)
            .onAppear {
                if answers.drukte.isEmpty { answers.drukte = "Maakt niet uit" }
            }
        }
    }
}

// MARK: - Herbruikbare subviews

struct QuizSectionTitle: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(Color(hex: "#FF6B35"))
            Text(title)
                .font(.headline)
        }
    }
}

struct OptionCard: View {
    let emoji: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(emoji)
                    .font(.system(size: 28))
                Text(label)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .multilineTextAlignment(.center)
                    .foregroundColor(isSelected ? Color(hex: "#FF6B35") : .primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? Color(hex: "#FF6B35").opacity(0.12) : Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isSelected ? Color(hex: "#FF6B35") : Color.clear, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

// MARK: - Stap 9: Reiservaring

struct Step9View: View {
    @Binding var answers: QuizAnswers

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            CountryListSection(
                title: "Welke landen heb je al bezocht?",
                intro: "Vink aan welke landen je al kent. We houden hier rekening mee.",
                selectedIDs: $answers.visitedCountries,
                selectionStyle: .visited
            )

            Divider()
                .padding(.vertical, 4)

            CountryListSection(
                title: "Welke landen wil je NIET zien?",
                intro: "Zijn er landen die je absoluut wil overslaan?",
                selectedIDs: $answers.excludedCountries,
                selectionStyle: .excluded
            )
        }
    }
}

// MARK: - CountryListSection

enum CountrySelectionStyle {
    case visited   // groen checkmark
    case excluded  // rood xmark
}

struct CountryListSection: View {
    let title: String
    let intro: String
    @Binding var selectedIDs: Set<String>
    let selectionStyle: CountrySelectionStyle

    @State private var searchText = ""

    private var filteredSorted: [Country] {
        let base = searchText.isEmpty
            ? Country.sorted(pinning: selectedIDs)
            : Country.filtered(by: searchText).sorted { a, b in
                let aSelected = selectedIDs.contains(a.id)
                let bSelected = selectedIDs.contains(b.id)
                if aSelected != bSelected { return aSelected }
                return a.name < b.name
            }
        return base
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: selectionStyle == .visited ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(selectionStyle == .visited ? .green : .red)
                        Text(title)
                            .font(.headline)
                    }
                    Text(intro)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if !selectedIDs.isEmpty {
                    Button("Wis") {
                        withAnimation { selectedIDs.removeAll() }
                    }
                    .font(.caption)
                    .foregroundColor(.red)
                }
            }

            // Zoekbalk
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Zoek land…", text: $searchText)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(10)

            // Badge met aantal geselecteerd
            if !selectedIDs.isEmpty {
                Text("\(selectedIDs.count) land\(selectedIDs.count == 1 ? "" : "en") geselecteerd")
                    .font(.caption2)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(selectionStyle == .visited ? Color.green : Color.red)
                    .cornerRadius(20)
            }

            // Landenlijst
            LazyVStack(spacing: 0) {
                ForEach(filteredSorted) { country in
                    let isSelected = selectedIDs.contains(country.id)
                    Button(action: {
                        withAnimation(.spring(response: 0.25)) {
                            if isSelected {
                                selectedIDs.remove(country.id)
                            } else {
                                selectedIDs.insert(country.id)
                            }
                        }
                    }) {
                        HStack(spacing: 12) {
                            Text(country.flag)
                                .font(.title3)

                            VStack(alignment: .leading, spacing: 1) {
                                Text(country.name)
                                    .font(.subheadline)
                                    .fontWeight(isSelected ? .semibold : .regular)
                                    .foregroundColor(.primary)
                                Text(country.region)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            if isSelected {
                                Image(systemName: selectionStyle == .visited ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(selectionStyle == .visited ? .green : .red)
                                    .font(.title3)
                            } else {
                                Circle()
                                    .strokeBorder(Color.secondary.opacity(0.35), lineWidth: 1.5)
                                    .frame(width: 22, height: 22)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .background(isSelected
                            ? (selectionStyle == .visited ? Color.green.opacity(0.07) : Color.red.opacity(0.07))
                            : Color.clear)
                    }
                    .buttonStyle(.plain)

                    Divider().padding(.leading, 56)
                }
            }
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
    }
}
