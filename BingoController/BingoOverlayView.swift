import SwiftUI

struct BingoOverlayView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var pulse = false
    @State private var rotate = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture {
                    vm.toggleBingo()
                }

            VStack(spacing: 0) {
                // Decorative ring
                ZStack {
                    Circle()
                        .stroke(
                            AngularGradient(
                                colors: [.yellow, .orange, .red, .yellow],
                                center: .center
                            ),
                            lineWidth: 6
                        )
                        .frame(width: pulse ? 360 : 340, height: pulse ? 360 : 340)
                        .rotationEffect(.degrees(rotate ? 360 : 0))
                        .animation(.linear(duration: 8).repeatForever(autoreverses: false), value: rotate)
                        .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulse)

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 0.12, green: 0.06, blue: 0.02).opacity(0.95),
                                    Color.black.opacity(0.85)
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 170
                            )
                        )
                        .frame(width: 320, height: 320)

                    VStack(spacing: -10) {
                        Text("🎉")
                            .font(.system(size: 60))
                        Text("BINGO!")
                            .font(.system(size: 72, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.yellow, .orange, Color(red: 1, green: 0.6, blue: 0.1)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: .orange.opacity(0.8), radius: 20, x: 0, y: 0)
                        Text("🎊")
                            .font(.system(size: 60))
                    }
                }

                Text("Нажмите B или коснитесь, чтобы закрыть")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                    .padding(.top, 24)
            }
        }
        .onAppear {
            pulse = true
            rotate = true
        }
        .onKeyPress("b") {
            vm.toggleBingo()
            return .handled
        }
    }
}
