import SwiftUI

struct LoadingView: View {
    @State private var appeared: Bool = false
    @State private var dotCount: Int = 0

    private let timer = Timer.publish(every: 0.4, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 16) {
                // Animated quill/pen icon
                Image(systemName: "pencil.line")
                    .font(.system(size: 32, weight: .ultraLight))
                    .foregroundColor(.black.opacity(0.6))
                    .rotationEffect(.degrees(appeared ? 0 : -10))
                    .animation(
                        .easeInOut(duration: 1.0).repeatForever(autoreverses: true),
                        value: appeared
                    )

                Text("Weaving your story\(dots)")
                    .font(.system(size: 16, weight: .light, design: .serif))
                    .foregroundColor(.black.opacity(0.6))
            }
            .opacity(appeared ? 1 : 0)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .onAppear {
            withAnimation(.easeOut(duration: 0.3)) {
                appeared = true
            }
        }
        .onReceive(timer) { _ in
            dotCount = (dotCount + 1) % 4
        }
    }

    private var dots: String {
        String(repeating: ".", count: dotCount)
    }
}

#Preview {
    LoadingView()
}
