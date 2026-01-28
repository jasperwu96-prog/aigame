import SwiftUI

struct WelcomeView: View {
    @ObservedObject var gameManager: GameManager
    @State private var showTitle = false
    @State private var showSubtitle = false
    @State private var showButton = false

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            VStack(spacing: 16) {
                Text("AI")
                    .font(.system(size: 72, weight: .ultraLight, design: .serif))
                    .tracking(20)
                    .opacity(showTitle ? 1 : 0)

                Text("ADVENTURE")
                    .font(.system(size: 24, weight: .light, design: .serif))
                    .tracking(12)
                    .opacity(showSubtitle ? 1 : 0)
            }

            Spacer()

            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    gameManager.startGame()
                }
            }) {
                Text("BEGIN")
                    .font(.system(size: 14, weight: .regular, design: .monospaced))
                    .tracking(4)
                    .foregroundColor(.black)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                    .overlay(
                        Rectangle()
                            .stroke(Color.black, lineWidth: 1)
                    )
            }
            .opacity(showButton ? 1 : 0)

            Spacer()
                .frame(height: 80)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .onAppear {
            withAnimation(.easeIn(duration: 0.8)) {
                showTitle = true
            }
            withAnimation(.easeIn(duration: 0.8).delay(0.4)) {
                showSubtitle = true
            }
            withAnimation(.easeIn(duration: 0.6).delay(0.8)) {
                showButton = true
            }
        }
    }
}

#Preview {
    WelcomeView(gameManager: GameManager())
}
