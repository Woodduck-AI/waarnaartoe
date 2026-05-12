import SwiftUI

enum AppScreen {
    case onboarding
    case quiz
    case summary
    case results
    case settings
}

struct ContentView: View {
    @StateObject private var viewModel = QuizViewModel()
    @State private var currentScreen: AppScreen = .onboarding

    var body: some View {
        ZStack {
            switch currentScreen {
            case .onboarding:
                OnboardingView {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        currentScreen = .quiz
                    }
                } onSettings: {
                    currentScreen = .settings
                }

            case .quiz:
                QuizView(viewModel: viewModel) {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        currentScreen = .summary
                    }
                } onBack: {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        currentScreen = .onboarding
                    }
                }

            case .summary:
                SummaryView(viewModel: viewModel) {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        currentScreen = .results
                    }
                } onEdit: {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        currentScreen = .quiz
                    }
                }

            case .results:
                ResultsView(viewModel: viewModel) {
                    viewModel.reset()
                    withAnimation(.easeInOut(duration: 0.4)) {
                        currentScreen = .onboarding
                    }
                }

            case .settings:
                SettingsView {
                    currentScreen = .onboarding
                }
            }
        }
    }
}
