import SwiftUI
import AVKit
import AVFoundation
import Combine
#if os(macOS)
import AppKit
#endif

class GameViewModel: ObservableObject {

    // MARK: - Persisted Settings
    @AppStorage("totalNumbers")        var totalNumbers: Int    = 74
    @AppStorage("videoFolderPath")     var videoFolderPath: String = ""
    @AppStorage("backgroundVideoPath") var backgroundVideoPath: String = ""
    @AppStorage("rulesVideoPath")      var rulesVideoPath: String = ""
    @AppStorage("bingoAudioPath")      var bingoAudioPath: String = ""

    @AppStorage("videoFolderBookmarkData")     private var videoFolderBookmarkData: Data = Data()
    @AppStorage("backgroundVideoBookmarkData") private var backgroundVideoBookmarkData: Data = Data()
    @AppStorage("rulesVideoBookmarkData")      private var rulesVideoBookmarkData: Data = Data()
    @AppStorage("bingoAudioBookmarkData")      private var bingoAudioBookmarkData: Data = Data()

    // Cell appearance
    @AppStorage("cellOpacity")         var cellOpacity: Double = 0.10
    @AppStorage("cellFontScale")       var cellFontScale: Double = 1.0
    @AppStorage("cellColorR")          var cellColorR: Double = 1.0
    @AppStorage("cellColorG")          var cellColorG: Double = 1.0
    @AppStorage("cellColorB")          var cellColorB: Double = 1.0
    @AppStorage("cellTextColorR")      var cellTextColorR: Double = 1.0
    @AppStorage("cellTextColorG")      var cellTextColorG: Double = 1.0
    @AppStorage("cellTextColorB")      var cellTextColorB: Double = 1.0
    @AppStorage("markedCellColorR")    var markedCellColorR: Double = 0.75
    @AppStorage("markedCellColorG")    var markedCellColorG: Double = 0.07
    @AppStorage("markedCellColorB")    var markedCellColorB: Double = 0.07
    @AppStorage("markedCrossColorR")   var markedCrossColorR: Double = 1.0
    @AppStorage("markedCrossColorG")   var markedCrossColorG: Double = 1.0
    @AppStorage("markedCrossColorB")   var markedCrossColorB: Double = 1.0
    @AppStorage("markedCrossScale")    var markedCrossScale: Double = 1.0

    var cellColor: Color {
        Color(red: cellColorR, green: cellColorG, blue: cellColorB)
    }

    var cellTextColor: Color {
        Color(red: cellTextColorR, green: cellTextColorG, blue: cellTextColorB)
    }

    var markedCellColor: Color {
        Color(red: markedCellColorR, green: markedCellColorG, blue: markedCellColorB)
    }

    var markedCrossColor: Color {
        Color(red: markedCrossColorR, green: markedCrossColorG, blue: markedCrossColorB)
    }

    // MARK: - Persisted Game State
    @AppStorage("markedNumbersData") private var markedNumbersData: Data = Data()
    @AppStorage("historyData")       private var historyData: Data       = Data()

    // MARK: - Published Game State
    @Published var markedNumbers: Set<Int> = []
    @Published var history: [Int]          = []

    // MARK: - UI State
    @Published var showSettings:    Bool = false
    @Published var showResetAlert:  Bool = false
    @Published var showBingo:       Bool = false
    @Published var videoOverlayURL: URL? = nil

    // MARK: - Players
    @Published var backgroundPlayer: AVPlayer?
    private var backgroundPlayerPath: String?
    private var backgroundEndObserver: NSObjectProtocol?
    private var bingoAudioPlayer: AVAudioPlayer?
    private var videoEndObserver: AnyCancellable?
    private var securityScopedURLs: [URL] = []

    // MARK: - Init
    init() {
        loadState()
        restoreSecurityScopedAccess()
    }

    deinit {
        if let backgroundEndObserver {
            NotificationCenter.default.removeObserver(backgroundEndObserver)
        }
        securityScopedURLs.forEach { $0.stopAccessingSecurityScopedResource() }
    }

    // MARK: - Persistence
    private func loadState() {
        if let decoded = try? JSONDecoder().decode(Set<Int>.self, from: markedNumbersData) {
            markedNumbers = decoded
        }
        if let decoded = try? JSONDecoder().decode([Int].self, from: historyData) {
            history = decoded
        }
    }

    private func saveState() {
        markedNumbersData = (try? JSONEncoder().encode(markedNumbers)) ?? Data()
        historyData       = (try? JSONEncoder().encode(history))       ?? Data()
    }

    // MARK: - Security-Scoped File Access
    func setVideoFolderURL(_ url: URL) {
        startSecurityScopedAccess(for: url)
        videoFolderPath = url.path
        videoFolderBookmarkData = makeSecurityScopedBookmark(for: url)
    }

    func setBackgroundVideoURL(_ url: URL) {
        startSecurityScopedAccess(for: url)
        backgroundVideoPath = url.path
        backgroundVideoBookmarkData = makeSecurityScopedBookmark(for: url)
        setupBackgroundPlayer()
    }

    func setRulesVideoURL(_ url: URL) {
        startSecurityScopedAccess(for: url)
        rulesVideoPath = url.path
        rulesVideoBookmarkData = makeSecurityScopedBookmark(for: url)
    }

    func setBingoAudioURL(_ url: URL) {
        startSecurityScopedAccess(for: url)
        bingoAudioPath = url.path
        bingoAudioBookmarkData = makeSecurityScopedBookmark(for: url)
        if showBingo {
            playBingoAudio()
        }
    }

    private func makeSecurityScopedBookmark(for url: URL) -> Data {
        #if os(macOS)
        let options: URL.BookmarkCreationOptions = [.withSecurityScope]
        #else
        let options: URL.BookmarkCreationOptions = []
        #endif

        return (try? url.bookmarkData(
            options: options,
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        )) ?? Data()
    }

    private func restoreSecurityScopedAccess() {
        restoreSecurityScopedAccess(from: videoFolderBookmarkData) { videoFolderPath = $0.path }
        restoreSecurityScopedAccess(from: backgroundVideoBookmarkData) { backgroundVideoPath = $0.path }
        restoreSecurityScopedAccess(from: rulesVideoBookmarkData) { rulesVideoPath = $0.path }
        restoreSecurityScopedAccess(from: bingoAudioBookmarkData) { bingoAudioPath = $0.path }
    }

    private func restoreSecurityScopedAccess(from bookmarkData: Data, updatePath: (URL) -> Void) {
        guard !bookmarkData.isEmpty else { return }
        var isStale = false

        do {
            #if os(macOS)
            let options: URL.BookmarkResolutionOptions = [.withSecurityScope]
            #else
            let options: URL.BookmarkResolutionOptions = []
            #endif

            let url = try URL(
                resolvingBookmarkData: bookmarkData,
                options: options,
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            )
            updatePath(url)
            startSecurityScopedAccess(for: url)
        } catch {
            print("Unable to restore file access: \(error.localizedDescription)")
        }
    }

    private func startSecurityScopedAccess(for url: URL) {
        guard !securityScopedURLs.contains(url) else { return }
        guard url.startAccessingSecurityScopedResource() else { return }
        securityScopedURLs.append(url)
    }

    // MARK: - Background Video
    func setupBackgroundPlayer() {
        guard !backgroundVideoPath.isEmpty else {
            clearBackgroundPlayer()
            return
        }
        guard backgroundPlayerPath != backgroundVideoPath else { return }

        let url = URL(fileURLWithPath: backgroundVideoPath)
        guard FileManager.default.fileExists(atPath: url.path) else {
            clearBackgroundPlayer()
            return
        }

        clearBackgroundPlayer()

        let player = AVPlayer(url: url)
        player.isMuted = true
        player.actionAtItemEnd = .none
        player.currentItem?.preferredForwardBufferDuration = 1

        backgroundEndObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem,
            queue: .main
        ) { _ in
            player.seek(to: .zero)
            player.play()
        }

        player.play()
        backgroundPlayer = player
        backgroundPlayerPath = backgroundVideoPath
    }

    private func clearBackgroundPlayer() {
        if let backgroundEndObserver {
            NotificationCenter.default.removeObserver(backgroundEndObserver)
            self.backgroundEndObserver = nil
        }
        backgroundPlayer?.pause()
        backgroundPlayer = nil
        backgroundPlayerPath = nil
    }

    // MARK: - Cell Interaction
    func selectNumber(_ n: Int) {
        guard !markedNumbers.contains(n) else { return }
        markedNumbers.insert(n)
        history.append(n)
        saveState()
        playVideo(for: n)
    }

    func deselectNumber(_ n: Int) {
        markedNumbers.remove(n)
        history.removeAll { $0 == n }
        saveState()
    }

    func undo() {
        guard let last = history.last else { return }
        markedNumbers.remove(last)
        history.removeLast()
        saveState()
    }

    func resetGame() {
        markedNumbers = []
        history       = []
        saveState()
    }

    // MARK: - Video Overlay
    func playVideo(for number: Int) {
        guard !videoFolderPath.isEmpty else { return }
        let folder = URL(fileURLWithPath: videoFolderPath)
        let url = folder.appendingPathComponent("\(number).mov")
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        videoOverlayURL = url
    }

    func playRulesVideo() {
        guard !rulesVideoPath.isEmpty else { return }
        let url = URL(fileURLWithPath: rulesVideoPath)
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        videoOverlayURL = url
    }

    func dismissVideoOverlay() {
        videoOverlayURL = nil
    }

    // MARK: - Export History
    var historyExportContent: String? {
        guard !history.isEmpty else { return nil }
        let lines = history.enumerated().map { idx, num in "\(idx + 1). Номер \(num)" }
        return "Порядок выбора номеров — Bingo Controller\n" +
               "Дата: \(Date().formatted(date: .long, time: .shortened))\n\n" +
               lines.joined(separator: "\n")
    }

    @MainActor
    func exportHistory() {
        guard let content = historyExportContent else { return }

        #if os(macOS)
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "bingo_history.txt"
        panel.allowedContentTypes = [.plainText]
        panel.canCreateDirectories = true

        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }

            do {
                try content.write(to: url, atomically: true, encoding: .utf8)
            } catch {
                NSAlert(error: error).runModal()
            }
        }
        #endif
    }

    // MARK: - Bingo Toggle
    func toggleBingo() {
        showBingo.toggle()
        if showBingo {
            playBingoAudio()
        } else {
            stopBingoAudio()
        }
    }

    private func playBingoAudio() {
        // Prefer user-selected audio file; fall back to bundle bingo.mp3
        let url: URL?
        if !bingoAudioPath.isEmpty {
            let custom = URL(fileURLWithPath: bingoAudioPath)
            url = FileManager.default.fileExists(atPath: custom.path)
                ? custom
                : Bundle.main.url(forResource: "bingo", withExtension: "mp3")
        } else {
            url = Bundle.main.url(forResource: "bingo", withExtension: "mp3")
        }
        guard let audioURL = url else { return }
        bingoAudioPlayer?.stop()
        bingoAudioPlayer = nil
        #if !os(macOS)
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif
        bingoAudioPlayer = try? AVAudioPlayer(contentsOf: audioURL)
        bingoAudioPlayer?.numberOfLoops = -1
        bingoAudioPlayer?.play()
    }

    private func stopBingoAudio() {
        bingoAudioPlayer?.stop()
        bingoAudioPlayer = nil
        #if !os(macOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif
    }
}
