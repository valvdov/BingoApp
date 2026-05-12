import SwiftUI
import AVKit
import AVFoundation

/// Full-window looping background video, muted, aspect-fill.
#if os(macOS)
struct BackgroundVideoView: NSViewRepresentable {
    @EnvironmentObject var vm: GameViewModel

    func makeNSView(context: Context) -> BackgroundPlayerView {
        let view = BackgroundPlayerView()
        view.player = vm.backgroundPlayer
        return view
    }

    func updateNSView(_ nsView: BackgroundPlayerView, context: Context) {
        nsView.player = vm.backgroundPlayer
    }
}

final class BackgroundPlayerView: NSView {
    private var playerLayer = AVPlayerLayer()

    var player: AVPlayer? {
        didSet {
            guard oldValue !== player else { return }
            playerLayer.player = player
        }
    }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        playerLayer.videoGravity = .resizeAspectFill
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
struct BackgroundVideoView: UIViewRepresentable {
    @EnvironmentObject var vm: GameViewModel

    func makeUIView(context: Context) -> BackgroundPlayerView {
        let view = BackgroundPlayerView()
        view.player = vm.backgroundPlayer
        return view
    }

    func updateUIView(_ uiView: BackgroundPlayerView, context: Context) {
        uiView.player = vm.backgroundPlayer
    }
}

final class BackgroundPlayerView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }

    private var playerLayer: AVPlayerLayer {
        layer as! AVPlayerLayer
    }

    var player: AVPlayer? {
        didSet {
            guard oldValue !== player else { return }
            playerLayer.player = player
            playerLayer.videoGravity = .resizeAspectFill
        }
    }
}
#endif
