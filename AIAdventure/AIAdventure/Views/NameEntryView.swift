import SwiftUI

struct NameEntryView: View {
    @ObservedObject var gameManager: GameManager
    @State private var showContent = false
    @FocusState private var isNameFieldFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 40) {
                Text("WHO ARE YOU?")
                    .font(.system(size: 12, weight: .regular, design: .monospaced))
                    .tracking(6)
                    .foregroundColor(.black.opacity(0.6))

                VStack(spacing: 8) {
                    TextField("", text: $gameManager.playerName)
                        .font(.system(size: 28, weight: .light, design: .serif))
                        .multilineTextAlignment(.center)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .focused($isNameFieldFocused)

                    Rectangle()
                        .fill(Color.black)
                        .frame(width: 200, height: 1)
                }

                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        gameManager.beginAdventure()
                    }
                }) {
                    Text("ENTER")
                        .font(.system(size: 12, weight: .regular, design: .monospaced))
                        .tracking(4)
                        .foregroundColor(gameManager.playerName.isEmpty ? .black.opacity(0.3) : .black)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .overlay(
                            Rectangle()
                                .stroke(gameManager.playerName.isEmpty ? Color.black.opacity(0.3) : Color.black, lineWidth: 1)
                        )
                }
                .disabled(gameManager.playerName.isEmpty)
            }
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 20)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .onTapGesture {
            isNameFieldFocused = false
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                showContent = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isNameFieldFocused = true
            }
        }
    }
}

#Preview {
    NameEntryView(gameManager: GameManager())
}
