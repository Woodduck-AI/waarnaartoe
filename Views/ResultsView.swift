import SwiftUI

struct ResultsView: View {
    @ObservedObject var viewModel: QuizViewModel
    let onRetry: () -> Void

    @State private var loadingMessageIndex = 0
    @State private var shareText: String = ""
    @State private var showingShare = false

    private let loadingMessages = [
        "We doorzoeken de wereld voor jou…",
        "Klimaat checken…",
        "Bestemmingen vergelijken…",
        "Top 3 samenstellen…",
        "Bijna klaar…"
    ]

    private let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()

    var body: some View {
        Group {
            if viewModel.isLoading {
                loadingView
            } else if let error = viewModel.errorMessage {
                errorView(error)
            } else {
                resultsScrollView
            }
        }
    }

    // MARK: - Loading

    private var loadingView: some View {
        VStack(spacing: 32) {
            Spacer()

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#FF6B35").opacity(0.15), Color(hex: "#FF3A8C").opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 140, height: 140)

                Image(systemName: "globe.europe.africa.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "#FF6B35"), Color(hex: "#FF3A8C")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .rotationEffect(.degrees(viewModel.isLoading ? 360 : 0))
                    .animation(
                        .linear(duration: 4).repeatForever(autoreverses: false),
                        value: viewModel.isLoading
                    )
            }

            VStack(spacing: 8) {
                Text(loadingMessages[loadingMessageIndex])
                    .font(.title3)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
                    .animation(.easeInOut, value: loadingMessageIndex)

                ProgressView()
                    .tint(Color(hex: "#FF6B35"))
            }

            Spacer()
        }
        .onReceive(timer) { _ in
            loadingMessageIndex = (loadingMessageIndex + 1) % loadingMessages.count
        }
    }

    // MARK: - Error

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundColor(.orange)

            Text("Er ging iets mis")
                .font(.title2)
                .fontWeight(.bold)

            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button("Opnieuw proberen") {
                Task { await viewModel.fetchDestinations() }
            }
            .foregroundColor(.white)
            .padding(.horizontal, 32)
            .padding(.vertical, 14)
            .background(Color(hex: "#FF6B35"))
            .cornerRadius(16)

            Button("Terug naar start", action: onRetry)
                .foregroundColor(.secondary)

            Spacer()
        }
    }

    // MARK: - Results

    private var resultsScrollView: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("Jouw top 3 🌍")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                    Text("Op basis van jouw reisprofiel")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 24)

                ForEach(viewModel.destinations) { destination in
                    DestinationCard(destination: destination)
                }

                HStack(spacing: 12) {
                    Button(action: onRetry) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Opnieuw")
                        }
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(hex: "#FF6B35"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(hex: "#FF6B35"), lineWidth: 2)
                        )
                    }

                    Button(action: prepareAndShare) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Deel")
                        }
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "#FF6B35"), Color(hex: "#FF3A8C")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                    }
                    .sheet(isPresented: $showingShare) {
                        ShareSheet(activityItems: [shareText])
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 20)
        }
    }

    private func prepareAndShare() {
        shareText = viewModel.destinations.map { d in
            "#\(d.rank) \(d.country) – \(d.city_or_region)\n\(d.tagline)\n\(d.reasons.prefix(2).joined(separator: " • "))"
        }.joined(separator: "\n\n")
        shareText = "Mijn top 3 vakantiebestemmingen via WaarNaarToe:\n\n" + shareText
        showingShare = true
    }
}

// MARK: - Destination Card

struct DestinationCard: View {
    let destination: DestinationResult

    private var regionGradient: LinearGradient {
        switch destination.rank {
        case 1:
            return LinearGradient(colors: [Color(hex: "#FF6B35"), Color(hex: "#FF3A8C")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 2:
            return LinearGradient(colors: [Color(hex: "#4ECDC4"), Color(hex: "#2980B9")], startPoint: .topLeading, endPoint: .bottomTrailing)
        default:
            return LinearGradient(colors: [Color(hex: "#7B2FBE"), Color(hex: "#4ECDC4")], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header afbeelding
            ZStack(alignment: .topTrailing) {
                regionGradient
                    .frame(height: 120)
                    .overlay(
                        Image(systemName: "globe.europe.africa.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white.opacity(0.25))
                    )

                if destination.rank == 1 {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                        Text("Beste match")
                            .font(.caption2)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.4))
                    .cornerRadius(20)
                    .padding(12)
                }

                VStack {
                    Spacer()
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            // Voor "Op één plek": grote stad/regio subkop
                            if destination.city_or_region == destination.country || destination.city_or_region.isEmpty {
                                Text(destination.country)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            } else {
                                Text(destination.city_or_region)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                Text(destination.country)
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.85))
                            }
                        }
                        Spacer()
                        Text("#\(destination.rank)")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(16)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 0))

            // Inhoud
            VStack(alignment: .leading, spacing: 12) {
                Text("„\(destination.tagline)"")
                    .font(.headline)
                    .italic()
                    .foregroundColor(.primary)

                // Redenen
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(destination.reasons, id: \.self) { reason in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Color(hex: "#4ECDC4"))
                                .font(.subheadline)
                                .padding(.top, 1)
                            Text(reason)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                        }
                    }
                }

                Divider()

                HStack(spacing: 16) {
                    Label(destination.estimated_budget_pp, systemImage: "eurosign.circle")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Spacer()

                    Label(destination.climate_in_period, systemImage: "thermometer.sun")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                // Reistijd vanuit vertrekpunt
                if let travelTime = destination.travel_time_from_departure, !travelTime.isEmpty {
                    Label(travelTime, systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                // Rondreis-stippenlijn
                if let stops = destination.route_stops, !stops.isEmpty {
                    Divider()
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Route", systemImage: "arrow.triangle.turn.up.right.diamond")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(hex: "#FF6B35"))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(Array(stops.enumerated()), id: \.offset) { index, stop in
                                    if index > 0 {
                                        Image(systemName: "chevron.right")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                    Text(stop)
                                        .font(.caption)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color(hex: "#FF6B35").opacity(0.1))
                                        .foregroundColor(Color(hex: "#FF6B35"))
                                        .cornerRadius(20)
                                }
                            }
                        }
                    }
                }

                if !destination.best_for.isEmpty {
                    Text(destination.best_for)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .italic()
                }

                // Revisit badge
                if destination.isRevisit {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.clockwise")
                            .font(.caption2)
                        Text("Nieuw te ontdekken")
                            .font(.caption2)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(Color(hex: "#4ECDC4"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color(hex: "#4ECDC4").opacity(0.12))
                    .cornerRadius(20)

                    if let reason = destination.revisitReason, !reason.isEmpty {
                        Text(reason)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .italic()
                    }
                }
            }
            .padding(16)
        }
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }
}

// MARK: - ShareSheet

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
