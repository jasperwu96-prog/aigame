import SwiftUI

struct ContentView: View {
    @StateObject private var gameManager = GameManager()

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            switch gameManager.currentPhase {
            case .welcome:
                WelcomeView(gameManager: gameManager)
                    .transition(.opacity)

            case .apiKeySetup:
                APIKeyView(gameManager: gameManager)
                    .transition(.opacity)

            case .nameEntry:
                NameEntryView(gameManager: gameManager)
                    .transition(.opacity)

            case .loading:
                LoadingView()
                    .transition(.opacity)

            case .playing, .continuing:
                GameView(gameManager: gameManager)
                    .transition(.opacity)

            case .summary:
                SummaryView(gameManager: gameManager)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: gameManager.currentPhase)
    }
}

#Preview {
    ContentView()
}
