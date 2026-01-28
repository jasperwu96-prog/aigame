import SwiftUI

struct SummaryView: View {
    @ObservedObject var gameManager: GameManager
    @State private var showHeader = false
    @State private var showChoices = false
    @State private var showButton = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 40) {
                    // Header
                    VStack(spacing: 16) {
                        Text("CHAPTER \(gameManager.chapterNumber)")
                            .font(.system(size: 10, weight: .regular, design: .monospaced))
                            .tracking(6)
                            .foregroundColor(.black.opacity(0.4))

                        Text("COMPLETE")
                            .font(.system(size: 32, weight: .ultraLight, design: .serif))
                            .tracking(8)
                    }
                    .padding(.top, 80)
                    .opacity(showHeader ? 1 : 0)

                    // Divider
                    Rectangle()
                        .fill(Color.black.opacity(0.2))
                        .frame(width: 40, height: 1)
                        .opacity(showHeader ? 1 : 0)

                    // Journey summary
                    VStack(spacing: 24) {
                        Text("YOUR JOURNEY")
                            .font(.system(size: 10, weight: .regular, design: .monospaced))
                            .tracking(4)
                            .foregroundColor(.black.opacity(0.5))

                        VStack(alignment: .leading, spacing: 20) {
                            ForEach(Array(gameManager.playerChoices.enumerated()), id: \.offset) { index, choice in
                                HStack(alignment: .top, spacing: 16) {
                                    Text("\(index + 1)")
                                        .font(.system(size: 11, weight: .light, design: .monospaced))
                                        .foregroundColor(.black.opacity(0.3))
                                        .frame(width: 20, alignment: .trailing)

                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(choice.choiceText)
                                            .font(.system(size: 15, weight: .regular, design: .serif))
                                            .foregroundColor(.black)

                                        Text(choice.consequence)
                                            .font(.system(size: 12, weight: .light, design: .serif))
                                            .foregroundColor(.black.opacity(0.5))
                                            .italic()
                                    }
                                }
                                .opacity(showChoices ? 1 : 0)
                                .offset(y: showChoices ? 0 : 10)
                                .animation(.easeOut(duration: 0.4).delay(Double(index) * 0.1), value: showChoices)
                            }
                        }
                        .padding(.horizontal, 32)
                    }

                    // Stats
                    VStack(spacing: 12) {
                        Rectangle()
                            .fill(Color.black.opacity(0.1))
                            .frame(height: 1)
                            .padding(.horizontal, 60)

                        HStack(spacing: 40) {
                            StatItem(label: "CHOICES", value: "\(gameManager.playerChoices.count)")
                            StatItem(label: "CHAPTER", value: "\(gameManager.chapterNumber)")
                        }
                        .padding(.vertical, 8)
                    }
                    .opacity(showChoices ? 1 : 0)

                    // Continue button
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            gameManager.continueAfterSummary()
                        }
                    }) {
                        Text("CONTINUE")
                            .font(.system(size: 12, weight: .regular, design: .monospaced))
                            .tracking(4)
                            .foregroundColor(.black)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 16)
                            .overlay(
                                Rectangle()
                                    .stroke(Color.black, lineWidth: 1)
                            )
                    }
                    .padding(.top, 20)
                    .opacity(showButton ? 1 : 0)

                    // New game option
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            gameManager.resetGame()
                        }
                    }) {
                        Text("NEW GAME")
                            .font(.system(size: 10, weight: .regular, design: .monospaced))
                            .tracking(2)
                            .foregroundColor(.black.opacity(0.4))
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 60)
                    .opacity(showButton ? 1 : 0)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                showHeader = true
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                showChoices = true
            }
            withAnimation(.easeOut(duration: 0.4).delay(0.8)) {
                showButton = true
            }
        }
    }
}

struct StatItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 24, weight: .light, design: .serif))
                .foregroundColor(.black)
            Text(label)
                .font(.system(size: 9, weight: .regular, design: .monospaced))
                .tracking(2)
                .foregroundColor(.black.opacity(0.4))
        }
    }
}

#Preview {
    let manager = GameManager()
    manager.playerName = "Traveler"
    manager.chapterNumber = 1
    manager.playerChoices = [
        PlayerChoice(sceneNumber: 0, choiceText: "Investigate the sound", consequence: "Your choice echoes through the fabric of this world."),
        PlayerChoice(sceneNumber: 1, choiceText: "Trust the stranger", consequence: "Something shifts in response to your decision."),
        PlayerChoice(sceneNumber: 2, choiceText: "Open the mysterious door", consequence: "The path ahead transforms before your eyes."),
        PlayerChoice(sceneNumber: 3, choiceText: "Follow the light", consequence: "Your resolve strengthens with each step forward."),
        PlayerChoice(sceneNumber: 4, choiceText: "Face your fear", consequence: "Destiny takes note of your actions.")
    ]
    return SummaryView(gameManager: manager)
}
