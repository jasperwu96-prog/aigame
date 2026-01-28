import SwiftUI

struct GameView: View {
    @ObservedObject var gameManager: GameManager
    @State private var showNarrative = false
    @State private var showChoices = false
    @State private var selectedChoice: Choice?

    var body: some View {
        VStack(spacing: 0) {
            // Progress indicator
            HStack(spacing: 8) {
                ForEach(0..<5, id: \.self) { index in
                    Rectangle()
                        .fill(index < gameManager.sceneNumber ? Color.black : Color.black.opacity(0.15))
                        .frame(height: 2)
                }
            }
            .padding(.horizontal, 32)
            .padding(.top, 60)
            .padding(.bottom, 20)

            // Chapter indicator
            Text("CHAPTER \(gameManager.chapterNumber)")
                .font(.system(size: 10, weight: .regular, design: .monospaced))
                .tracking(4)
                .foregroundColor(.black.opacity(0.4))
                .padding(.bottom, 40)

            ScrollView {
                VStack(spacing: 48) {
                    // Narrative
                    if let scene = gameManager.currentScene {
                        Text(scene.narrative)
                            .font(.system(size: 20, weight: .light, design: .serif))
                            .lineSpacing(8)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .opacity(showNarrative ? 1 : 0)
                            .offset(y: showNarrative ? 0 : 10)

                        // Choices
                        VStack(spacing: 16) {
                            ForEach(Array(scene.choices.enumerated()), id: \.element.id) { index, choice in
                                ChoiceButton(
                                    choice: choice,
                                    index: index + 1,
                                    isSelected: selectedChoice?.id == choice.id
                                ) {
                                    selectChoice(choice)
                                }
                                .opacity(showChoices ? 1 : 0)
                                .offset(y: showChoices ? 0 : 10)
                                .animation(.easeOut(duration: 0.4).delay(Double(index) * 0.1), value: showChoices)
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .onChange(of: gameManager.sceneNumber) { _, _ in
            resetAnimations()
        }
        .onAppear {
            animateIn()
        }
    }

    private func selectChoice(_ choice: Choice) {
        selectedChoice = choice
        withAnimation(.easeOut(duration: 0.2)) {
            showNarrative = false
            showChoices = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            gameManager.makeChoice(choice)
            selectedChoice = nil
        }
    }

    private func resetAnimations() {
        showNarrative = false
        showChoices = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            animateIn()
        }
    }

    private func animateIn() {
        withAnimation(.easeOut(duration: 0.5)) {
            showNarrative = true
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
            showChoices = true
        }
    }
}

struct ChoiceButton: View {
    let choice: Choice
    let index: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Text("\(index)")
                    .font(.system(size: 12, weight: .light, design: .monospaced))
                    .foregroundColor(.black.opacity(0.4))
                    .frame(width: 24)

                Text(choice.text)
                    .font(.system(size: 16, weight: .light, design: .serif))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.leading)

                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(
                Rectangle()
                    .stroke(isSelected ? Color.black : Color.black.opacity(0.2), lineWidth: 1)
            )
            .background(isSelected ? Color.black.opacity(0.05) : Color.clear)
        }
    }
}

#Preview {
    let manager = GameManager()
    manager.playerName = "Traveler"
    manager.beginAdventure()
    return GameView(gameManager: manager)
}
