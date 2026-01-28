import SwiftUI

struct APIKeyView: View {
    @ObservedObject var gameManager: GameManager
    @State private var apiKey: String = ""
    @State private var showKey: Bool = false
    @State private var showError: Bool = false
    @State private var isValidating: Bool = false
    @State private var appeared: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 32) {
                // Title
                VStack(spacing: 8) {
                    Text("AI STORYTELLER")
                        .font(.system(size: 12, weight: .regular, design: .monospaced))
                        .tracking(6)
                        .foregroundColor(.black.opacity(0.4))

                    Text("Enter your OpenAI key")
                        .font(.system(size: 24, weight: .light, design: .serif))
                        .foregroundColor(.black)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)

                // Description
                Text("Your API key is stored locally on your device and never shared. Get one at platform.openai.com")
                    .font(.system(size: 14, weight: .light, design: .serif))
                    .foregroundColor(.black.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 10)

                // Input field
                VStack(spacing: 16) {
                    HStack {
                        Group {
                            if showKey {
                                TextField("sk-...", text: $apiKey)
                            } else {
                                SecureField("sk-...", text: $apiKey)
                            }
                        }
                        .font(.system(size: 16, weight: .light, design: .monospaced))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                        Button(action: { showKey.toggle() }) {
                            Image(systemName: showKey ? "eye.slash" : "eye")
                                .foregroundColor(.black.opacity(0.4))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(
                        Rectangle()
                            .stroke(showError ? Color.red.opacity(0.5) : Color.black.opacity(0.2), lineWidth: 1)
                    )
                    .padding(.horizontal, 32)

                    if showError {
                        Text("Invalid API key format")
                            .font(.system(size: 12, weight: .light, design: .serif))
                            .foregroundColor(.red.opacity(0.8))
                    }
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)

                // Buttons
                VStack(spacing: 16) {
                    Button(action: validateAndContinue) {
                        HStack {
                            if isValidating {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                                    .scaleEffect(0.8)
                                    .tint(.white)
                            }
                            Text(isValidating ? "VALIDATING" : "CONTINUE")
                                .font(.system(size: 12, weight: .regular, design: .monospaced))
                                .tracking(4)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(apiKey.isEmpty ? Color.black.opacity(0.3) : Color.black)
                    }
                    .disabled(apiKey.isEmpty || isValidating)
                    .padding(.horizontal, 32)

                    Button(action: { gameManager.skipAPISetup() }) {
                        Text("SKIP FOR NOW")
                            .font(.system(size: 11, weight: .regular, design: .monospaced))
                            .tracking(2)
                            .foregroundColor(.black.opacity(0.4))
                    }
                    .disabled(isValidating)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)
            }

            Spacer()

            // Footer note
            Text("Without an API key, stories will use basic templates")
                .font(.system(size: 11, weight: .light, design: .serif))
                .foregroundColor(.black.opacity(0.3))
                .padding(.bottom, 40)
                .opacity(appeared ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                appeared = true
            }
        }
    }

    private func validateAndContinue() {
        showError = false

        // Basic validation - key should start with sk-
        guard apiKey.hasPrefix("sk-") && apiKey.count > 20 else {
            showError = true
            return
        }

        isValidating = true

        // Save and continue
        gameManager.setAPIKey(apiKey)

        // Small delay for UX
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isValidating = false
            gameManager.completeAPISetup()
        }
    }
}

#Preview {
    let manager = GameManager()
    return APIKeyView(gameManager: manager)
}
