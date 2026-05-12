import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif
internal import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject var vm: GameViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var draftTotal: Int = 74

    var body: some View {
        VStack(spacing: 0) {
            // Header
            ZStack {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Rectangle()
                            .frame(height: 1)
                            .foregroundStyle(Color.white.opacity(0.12)),
                        alignment: .bottom
                    )
                HStack {
                    Text("Настройки")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Spacer()
                    Button {
                        applyAndDismiss()
                    } label: {
                        Text("Готово")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 7)
                            .background(Color.blue.opacity(0.8), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
            }
            .frame(height: 60)

            ScrollView {
                VStack(spacing: 20) {
                    // Game Settings
                    SettingsSection(title: "Игра") {
                        HStack {
                            Label("Всего номеров", systemImage: "number.circle")
                                .foregroundStyle(.white.opacity(0.85))
                            Spacer()
                            TextField("", value: $draftTotal, format: .number)
                                .frame(width: 70)
                                .textFieldStyle(.roundedBorder)
                                .multilineTextAlignment(.center)
                        }
                    }

                    SettingsSection(title: "Ячейки") {
                        SettingsSliderRow(
                            label: "Прозрачность ячеек",
                            value: $vm.cellOpacity,
                            range: 0.05...1.0,
                            displayValue: "\(Int(vm.cellOpacity * 100))%"
                        )
                        Divider().opacity(0.3)
                        SettingsSliderRow(
                            label: "Размер цифр",
                            value: $vm.cellFontScale,
                            range: 0.7...1.5,
                            displayValue: String(format: "%.0f%%", vm.cellFontScale * 100)
                        )
                        Divider().opacity(0.3)
                        ColorPicker("Цвет ячеек", selection: cellColorBinding, supportsOpacity: false)
                            .foregroundStyle(.white.opacity(0.85))
                        Divider().opacity(0.3)
                        ColorPicker("Цвет цифр", selection: cellTextColorBinding, supportsOpacity: false)
                            .foregroundStyle(.white.opacity(0.85))
                    }

                    SettingsSection(title: "Отмеченные ячейки") {
                        SettingsSliderRow(
                            label: "Размер крестика",
                            value: $vm.markedCrossScale,
                            range: 0.6...1.5,
                            displayValue: String(format: "%.0f%%", vm.markedCrossScale * 100)
                        )
                        Divider().opacity(0.3)
                        ColorPicker("Цвет отмеченной ячейки", selection: markedCellColorBinding, supportsOpacity: false)
                            .foregroundStyle(.white.opacity(0.85))
                        Divider().opacity(0.3)
                        ColorPicker("Цвет крестика", selection: markedCrossColorBinding, supportsOpacity: false)
                            .foregroundStyle(.white.opacity(0.85))
                    }

                    // Paths
                    SettingsSection(title: "Видео") {
                        PathPickerRow(
                            label: "Папка с номерами",
                            icon: "folder.fill",
                            path: $vm.videoFolderPath,
                            isDirectory: true,
                            onPick: vm.setVideoFolderURL
                        )
                        Divider().opacity(0.3)
                        PathPickerRow(
                            label: "Фоновое видео",
                            icon: "play.rectangle.fill",
                            path: $vm.backgroundVideoPath,
                            isDirectory: false,
                            allowedContentTypes: [.movie, .video, .audiovisualContent],
                            onPick: vm.setBackgroundVideoURL
                        )
                        Divider().opacity(0.3)
                        PathPickerRow(
                            label: "Видео правил",
                            icon: "questionmark.video.fill",
                            path: $vm.rulesVideoPath,
                            isDirectory: false,
                            allowedContentTypes: [.movie, .video, .audiovisualContent],
                            onPick: vm.setRulesVideoURL
                        )
                    }

                    SettingsSection(title: "Аудио") {
                        PathPickerRow(
                            label: "Песня BINGO",
                            icon: "music.note",
                            path: $vm.bingoAudioPath,
                            isDirectory: false,
                            allowedContentTypes: [.audio],
                            onPick: vm.setBingoAudioURL
                        )
                    }

                    // Help
                    SettingsSection(title: "Управление") {
                        VStack(alignment: .leading, spacing: 8) {
                            ShortcutRow(key: "B", action: "Показать/скрыть BINGO")
                            ShortcutRow(key: "2× Tap", action: "Снять отметку с ячейки")
                            ShortcutRow(key: "Long Press", action: "Снять отметку с ячейки")
                        }
                    }
                }
                .padding(24)
            }
        }
        .frame(width: 520, height: 720)
        .background(Color(red: 0.1, green: 0.1, blue: 0.12))
        .onAppear {
            draftTotal = vm.totalNumbers
        }
    }

    private var cellColorBinding: Binding<Color> {
        Binding(
            get: { vm.cellColor },
            set: { color in
                let rgb = rgbComponents(from: color)
                vm.cellColorR = rgb.red
                vm.cellColorG = rgb.green
                vm.cellColorB = rgb.blue
            }
        )
    }

    private var cellTextColorBinding: Binding<Color> {
        Binding(
            get: { vm.cellTextColor },
            set: { color in
                let rgb = rgbComponents(from: color)
                vm.cellTextColorR = rgb.red
                vm.cellTextColorG = rgb.green
                vm.cellTextColorB = rgb.blue
            }
        )
    }

    private var markedCellColorBinding: Binding<Color> {
        Binding(
            get: { vm.markedCellColor },
            set: { color in
                let rgb = rgbComponents(from: color)
                vm.markedCellColorR = rgb.red
                vm.markedCellColorG = rgb.green
                vm.markedCellColorB = rgb.blue
            }
        )
    }

    private var markedCrossColorBinding: Binding<Color> {
        Binding(
            get: { vm.markedCrossColor },
            set: { color in
                let rgb = rgbComponents(from: color)
                vm.markedCrossColorR = rgb.red
                vm.markedCrossColorG = rgb.green
                vm.markedCrossColorB = rgb.blue
            }
        )
    }

    private func rgbComponents(from color: Color) -> (red: Double, green: Double, blue: Double) {
        #if os(macOS)
        let resolvedColor = NSColor(color).usingColorSpace(.deviceRGB) ?? .white
        return (
            Double(resolvedColor.redComponent),
            Double(resolvedColor.greenComponent),
            Double(resolvedColor.blueComponent)
        )
        #else
        let resolvedColor = UIColor(color)
        var red = CGFloat(1)
        var green = CGFloat(1)
        var blue = CGFloat(1)
        var alpha = CGFloat(1)
        resolvedColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return (Double(red), Double(green), Double(blue))
        #endif
    }

    private func applyAndDismiss() {
        if draftTotal > 0 { vm.totalNumbers = draftTotal }
        dismiss()
    }
}

// MARK: - Section Container
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.4))
                .tracking(1.5)

            VStack(spacing: 10) {
                content()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.07))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.white.opacity(0.10), lineWidth: 1)
                    )
            )
        }
    }
}

// MARK: - Slider Row
struct SettingsSliderRow: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let displayValue: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
                Text(displayValue)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.55))
            }
            Slider(value: $value, in: range)
        }
    }
}

// MARK: - Path Picker Row
struct PathPickerRow: View {
    let label: String
    let icon: String
    @Binding var path: String
    let isDirectory: Bool
    var allowedContentTypes: [UTType] = []
    let onPick: (URL) -> Void

    @State private var isImporterPresented = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(.white.opacity(0.7))
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                Text(path.isEmpty ? "Не выбрано" : path)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.4))
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer()

            Button("Выбрать") {
                pickPath()
            }
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.85))
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(Color.blue.opacity(0.25), in: Capsule())
            .overlay(Capsule().stroke(Color.blue.opacity(0.4), lineWidth: 1))
            .buttonStyle(.plain)
        }
        #if !os(macOS)
        .fileImporter(
            isPresented: $isImporterPresented,
            allowedContentTypes: pickerContentTypes,
            allowsMultipleSelection: false
        ) { result in
            guard case .success(let urls) = result, let url = urls.first else { return }
            onPick(url)
        }
        #endif
    }

    private var pickerContentTypes: [UTType] {
        if isDirectory { return [.folder] }
        return allowedContentTypes.isEmpty ? [.item] : allowedContentTypes
    }

    private func pickPath() {
        #if os(macOS)
        let panel = NSOpenPanel()
        panel.canChooseDirectories = isDirectory
        panel.canChooseFiles = !isDirectory
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        if !isDirectory {
            panel.allowedContentTypes = pickerContentTypes
        }
        if panel.runModal() == .OK, let url = panel.url {
            onPick(url)
        }
        #else
        isImporterPresented = true
        #endif
    }
}

// MARK: - Shortcut Row
struct ShortcutRow: View {
    let key: String
    let action: String

    var body: some View {
        HStack {
            Text(key)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.2), lineWidth: 1))
            Text(action)
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(.white.opacity(0.65))
        }
    }
}
