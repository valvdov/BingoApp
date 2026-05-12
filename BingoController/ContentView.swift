import SwiftUI
import AVKit

struct ContentView: View {
    @EnvironmentObject var vm: GameViewModel
    @FocusState private var isFocused: Bool

    var body: some View {
        ZStack {
            // ── 1. Background Video ──────────────────────────────────────────
            BackgroundVideoView()
                .ignoresSafeArea()

            // ── 2. Main Content ──────────────────────────────────────────────
            VStack(spacing: 0) {
                HeaderView()
                BingoGridView()
                    .padding(.horizontal, 16)
                    .padding(.vertical, gridVerticalPadding)
                BottomControlsView()
            }
            .ignoresSafeArea(edges: .top)

            // ── 3. Video Overlay ─────────────────────────────────────────────
            if let url = vm.videoOverlayURL {
                VideoOverlayView(url: url)
                    .transition(.opacity.animation(.easeInOut(duration: 0.25)))
                    .zIndex(10)
            }

            // ── 4. BINGO Overlay ─────────────────────────────────────────────
            if vm.showBingo {
                BingoOverlayView()
                    .transition(.scale(scale: 0.7).combined(with: .opacity).animation(.spring(response: 0.45, dampingFraction: 0.65)))
                    .zIndex(20)
            }
        }
        // Settings Sheet
        .sheet(isPresented: $vm.showSettings) {
            SettingsView()
                .environmentObject(vm)
        }
        // Reset confirmation
        .alert("Сбросить игру?", isPresented: $vm.showResetAlert) {
            Button("Сбросить", role: .destructive) { vm.resetGame() }
            Button("Отмена",   role: .cancel)       { }
        } message: {
            Text("Все отмеченные номера будут сброшены. Это действие необратимо.")
        }
        // Keyboard shortcut: B = toggle BINGO
        .focusable()
        .focused($isFocused)
        .onKeyPress("b") {
            vm.toggleBingo()
            return .handled
        }
        .onAppear {
            isFocused = true
            vm.setupBackgroundPlayer()
        }
        .onChange(of: vm.backgroundVideoPath) {
            vm.setupBackgroundPlayer()
        }
    }

    private var gridVerticalPadding: CGFloat {
        #if os(macOS)
        8
        #else
        4
        #endif
    }
}

// MARK: - Preview
#Preview {
    ContentView()
        .environmentObject(GameViewModel())
        .frame(width: 1100, height: 720)
}
