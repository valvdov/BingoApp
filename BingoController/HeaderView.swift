import SwiftUI

struct HeaderView: View {
    @EnvironmentObject var vm: GameViewModel

    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color.black.opacity(0.30))
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(Color.white.opacity(0.12)),
                    alignment: .bottom
                )

            HStack {
                // Marked count badge
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.square.fill")
                        .foregroundStyle(.red.opacity(0.9))
                    Text("\(vm.markedNumbers.count) / \(vm.totalNumbers)")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.white.opacity(0.08), in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.12), lineWidth: 1))

                Spacer()

                // Title
                Text("BINGO")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color(red: 1, green: 0.85, blue: 0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)

                Spacer()

                // Settings gear
                Button {
                    vm.showSettings = true
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(.white.opacity(0.75))
                        .padding(8)
                        .background(.white.opacity(0.08), in: Circle())
                        .overlay(Circle().stroke(Color.white.opacity(0.12), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .help("Настройки")
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .padding(.top, 18)
        }
        .frame(height: 70)
    }
}
