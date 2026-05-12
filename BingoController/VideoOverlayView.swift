import SwiftUI
import AVKit
import AVFoundation
import Combine

struct VideoOverlayView: View {
    @EnvironmentObject var vm: GameViewModel
    let url: URL

    @State private var player: AVPlayer?
    @State private var endObserver: AnyCancellable?
    @State private var timeObserver: Any?
    @State private var isPlaying = false
    @State private var currentTime = 0.0
    @State private var duration = 0.0
    @State private var isSeeking = false
    @State private var showControls = true
    @State private var hideControlsTask: DispatchWorkItem?
    @FocusState private var isFocused: Bool

    var body: some View {
        ZStack {
            // Black fullscreen backdrop
            Color.black
                .ignoresSafeArea()
                .onTapGesture { handlePlaybackTap() }

            if let player {
                PlainVideoPlayerView(player: player)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture { handlePlaybackTap() }
            }

            if showControls {
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 34, weight: .medium))
                                .foregroundStyle(.white.opacity(0.75))
                                .shadow(color: .black.opacity(0.6), radius: 8, x: 0, y: 2)
                                .padding(20)
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer()

                    videoProgressBar
                        .padding(.horizontal, 36)
                        .padding(.bottom, 28)
                }
                .transition(.opacity)
            }
        }
        .focusable()
        .focused($isFocused)
        .onKeyPress(.escape) {
            dismiss()
            return .handled
        }
        .onKeyPress(.space) {
            togglePlayback()
            revealControlsTemporarily()
            return .handled
        }
        .onAppear {
            let p = AVPlayer(url: url)
            player = p
            isPlaying = false
            currentTime = 0
            duration = 0
            showControls = true
            isFocused = true
            addTimeObserver(to: p)
            revealControlsTemporarily()

            // Auto-dismiss when the video reaches the end
            endObserver = NotificationCenter.default
                .publisher(for: .AVPlayerItemDidPlayToEndTime, object: p.currentItem)
                .receive(on: DispatchQueue.main)
                .sink { _ in dismiss() }
        }
        .onDisappear {
            if let timeObserver, let player {
                player.removeTimeObserver(timeObserver)
            }
            player?.pause()
            player = nil
            isPlaying = false
            currentTime = 0
            duration = 0
            hideControlsTask?.cancel()
            hideControlsTask = nil
            timeObserver = nil
            endObserver = nil
        }
    }

    private var videoProgressBar: some View {
        HStack(spacing: 12) {
            Text(formattedTime(currentTime))
                .frame(width: 48, alignment: .trailing)

            Slider(
                value: Binding(
                    get: { currentTime },
                    set: { currentTime = $0 }
                ),
                in: 0...max(duration, 0.1),
                onEditingChanged: { editing in
                    isSeeking = editing
                    if editing {
                        revealControls()
                    } else {
                        seek(to: currentTime)
                        isFocused = true
                        revealControlsTemporarily()
                    }
                }
            )

            Text(formattedTime(duration))
                .frame(width: 48, alignment: .leading)
        }
        .font(.system(size: 12, weight: .semibold, design: .monospaced))
        .foregroundStyle(.white.opacity(0.85))
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func handlePlaybackTap() {
        togglePlayback()
        revealControlsTemporarily()
    }

    private func togglePlayback() {
        guard let player else { return }

        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            if duration > 0, currentTime >= duration - 0.05 {
                seek(to: 0)
            }
            player.play()
            isPlaying = true
        }
    }

    private func revealControls() {
        hideControlsTask?.cancel()
        withAnimation(.easeInOut(duration: 0.18)) {
            showControls = true
        }
    }

    private func revealControlsTemporarily() {
        revealControls()

        let task = DispatchWorkItem {
            withAnimation(.easeInOut(duration: 0.25)) {
                showControls = false
            }
        }
        hideControlsTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: task)
    }

    private func addTimeObserver(to player: AVPlayer) {
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 1.0 / 60.0, preferredTimescale: 600),
            queue: .main
        ) { time in
            updateProgress(player: player, time: time)
        }
    }

    private func updateProgress(player: AVPlayer, time: CMTime) {
        let itemDuration = player.currentItem?.duration.seconds ?? 0
        if itemDuration.isFinite, itemDuration > 0 {
            duration = itemDuration
        }

        let seconds = time.seconds
        if seconds.isFinite, !isSeeking {
            currentTime = seconds
        }
    }

    private func seek(to seconds: Double) {
        let target = CMTime(seconds: max(0, min(seconds, duration)), preferredTimescale: 600)
        player?.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero)
    }

    private func formattedTime(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds > 0 else { return "0:00" }
        let totalSeconds = Int(seconds.rounded())
        return String(format: "%d:%02d", totalSeconds / 60, totalSeconds % 60)
    }

    private func dismiss() {
        withAnimation(.easeInOut(duration: 0.2)) {
            vm.dismissVideoOverlay()
        }
    }
}

#if os(macOS)
private struct PlainVideoPlayerView: NSViewRepresentable {
    let player: AVPlayer

    func makeNSView(context: Context) -> PlainVideoPlayerPlatformView {
        let view = PlainVideoPlayerPlatformView()
        view.player = player
        return view
    }

    func updateNSView(_ nsView: PlainVideoPlayerPlatformView, context: Context) {
        nsView.player = player
    }
}

private final class PlainVideoPlayerPlatformView: NSView {
    private let playerLayer = AVPlayerLayer()

    var player: AVPlayer? {
        didSet {
            guard oldValue !== player else { return }
            playerLayer.player = player
        }
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor
        playerLayer.videoGravity = .resizeAspect
        playerLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        layer?.addSublayer(playerLayer)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        playerLayer.frame = bounds
    }
}
#else
private struct PlainVideoPlayerView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> PlainVideoPlayerPlatformView {
        let view = PlainVideoPlayerPlatformView()
        view.player = player
        return view
    }

    func updateUIView(_ uiView: PlainVideoPlayerPlatformView, context: Context) {
        uiView.player = player
    }
}

private final class PlainVideoPlayerPlatformView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }

    private var playerLayer: AVPlayerLayer {
        layer as! AVPlayerLayer
    }

    var player: AVPlayer? {
        didSet {
            guard oldValue !== player else { return }
            playerLayer.player = player
            playerLayer.videoGravity = .resizeAspect
        }
    }
}
#endif
