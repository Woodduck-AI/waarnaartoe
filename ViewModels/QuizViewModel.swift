import Foundation
import SwiftUI

@MainActor
class QuizViewModel: ObservableObject {
    @Published var answers = QuizAnswers()
    @Published var currentStep: Int = 0
    @Published var destinations: [DestinationResult] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private let service = AnthropicService()

    func fetchDestinations() async {
        isLoading = true
        errorMessage = nil
        destinations = []

        do {
            let results = try await service.fetchDestinations(answers: answers)
            destinations = results
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func reset() {
        answers = QuizAnswers()
        currentStep = 0
        destinations = []
        errorMessage = nil
        isLoading = false
    }
}
