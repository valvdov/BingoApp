import SwiftUI
internal import UniformTypeIdentifiers

struct BottomControlsView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var exportDocument = HistoryTextDocument(text: "")
    @State private var isExportPresented = false

    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color.black.opacity(0.30))
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(Color.white.opacity(0.15)),
                    alignment: .top
                )

            HStack(spacing: 16) {
                // Undo
                ControlButton(
                    label: "Отмена",
                    icon: "arrow.uturn.backward.circle.fill",
                    color: .orange,
                    isDisabled: vm.history.isEmpty
                ) {
                    vm.undo()
                }

                Spacer()

                // Rules
                ControlButton(
                    label: "Правила",
                    icon: "questionmark.circle.fill",
                    color: .blue
                ) {
                    vm.playRulesVideo()
                }

                Spacer()

                // Export history
                ControlButton(
                    label: "Скачать",
                    icon: "arrow.down.circle.fill",
                    color: .green,
                    isDisabled: vm.history.isEmpty
                ) {
                    #if os(macOS)
                    vm.exportHistory()
                    #else
                    if let content = vm.historyExportContent {
                        exportDocument = HistoryTextDocument(text: content)
                        isExportPresented = true
                    }
                    #endif
                }

                Spacer()

                // Reset
                ControlButton(
                    label: "Сброс",
                    icon: "xmark.circle.fill",
                    color: .red,
                    isDisabled: vm.markedNumbers.isEmpty
                ) {
                    vm.showResetAlert = true
                }
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.top, 12)
            .padding(.bottom, bottomPadding)
        }
        .frame(height: barHeight)
        #if !os(macOS)
        .fileExporter(
            isPresented: $isExportPresented,
            document: exportDocument,
            contentType: .plainText,
            defaultFilename: "bingo_history.txt"
        ) { _ in }
        #endif
    }

    private var barHeight: CGFloat {
        #if os(macOS)
        70
        #else
        92
        #endif
    }

    private var horizontalPadding: CGFloat {
        #if os(macOS)
        40
        #else
        28
        #endif
    }

    private var bottomPadding: CGFloat {
        #if os(macOS)
        14
        #else
        24
        #endif
    }
}

struct HistoryTextDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }

    var text: String

    init(text: String) {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        text = ""
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

// MARK: - Reusable Control Button
struct ControlButton: View {
    let label: String
    let icon: String
    let color: Color
    var isDisabled: Bool = false
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(label)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(isDisabled ? .white.opacity(0.3) : (isHovered ? color : .white.opacity(0.85)))
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isHovered && !isDisabled ? color.opacity(0.2) : Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(isHovered && !isDisabled ? color.opacity(0.5) : Color.white.opacity(0.12), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
        .animation(.easeInOut(duration: 0.15), value: isDisabled)
    }
}
