import SwiftUI

struct OnboardingView: View {
    let onStart: () -> Void
    let onSettings: () -> Void

    @State private var titleOpacity: Double = 0
    @State private var titleOffset: CGFloat = 30
    @State private var subtitleOpacity: Double = 0
    @State private var buttonOpacity: Double = 0

    var body: some View {
        ZStack {
            // Gradient achtergrond — zonsondergang
            LinearGradient(
                colors: [
                    Color(hex: "#FF6B35"),
                    Color(hex: "#FF3A8C"),
                    Color(hex: "#7B2FBE")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button(action: onSettings) {
                        Image(systemName: "gearshape")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.8))
                            .padding()
                    }
                }

                Spacer()

                VStack(spacing: 20) {
                    Image(systemName: "airplane.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.white.opacity(0.9))
                        .opacity(titleOpacity)

                    Text("Waar wil jij\nnaartoe?")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .offset(y: titleOffset)
                        .opacity(titleOpacity)

                    Text("Beantwoord een paar vragen en wij\nvinden jouw perfecte vakantie.")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .opacity(subtitleOpacity)
                }

                Spacer()

                VStack(spacing: 16) {
                    Button(action: onStart) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Start de quiz")
                                .fontWeight(.semibold)
                        }
                        .font(.headline)
                        .foregroundColor(Color(hex: "#7B2FBE"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                    }
                    .padding(.horizontal, 32)
                    .opacity(buttonOpacity)

                    Text("Geen account nodig • Gratis te gebruiken")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .opacity(buttonOpacity)
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                titleOpacity = 1
                titleOffset = 0
            }
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
                subtitleOpacity = 1
            }
            withAnimation(.easeOut(duration: 0.6).delay(0.6)) {
                buttonOpacity = 1
            }
        }
    }
}
