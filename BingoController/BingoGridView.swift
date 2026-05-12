import SwiftUI

// MARK: - Grid
struct BingoGridView: View {
    @EnvironmentObject var vm: GameViewModel

    var body: some View {
        GeometryReader { geo in
            // Calculate rows needed, then fit cell height so all rows are visible
            let total    = max(1, vm.totalNumbers)
            let rows     = Int(ceil(Double(total) / 10.0))
            let spacing  = CGFloat(6)
            let cellW    = (geo.size.width  - spacing * 9) / 10
            let cellH    = (geo.size.height - spacing * CGFloat(rows - 1)) / CGFloat(rows)
            let cellSize = min(cellW, cellH)  // square, fits all without scrolling
            let columns  = Array(repeating: GridItem(.fixed(cellSize), spacing: spacing), count: 10)

            LazyVGrid(columns: columns, spacing: spacing) {
                ForEach(1...total, id: \.self) { number in
                    BingoCellView(
                        number: number,
                        isMarked: vm.markedNumbers.contains(number),
                        cellSize: cellSize,
                        cellColor: vm.cellColor,
                        textColor: vm.cellTextColor,
                        markedCellColor: vm.markedCellColor,
                        markedCrossColor: vm.markedCrossColor,
                        opacity: vm.cellOpacity,
                        fontScale: vm.cellFontScale,
                        crossScale: vm.markedCrossScale
                    )
                    .onTapGesture(count: 2) { vm.deselectNumber(number) }
                    .onTapGesture(count: 1) { vm.selectNumber(number)   }
                    .onLongPressGesture(minimumDuration: 0.5) { vm.deselectNumber(number) }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}

// MARK: - Cell
struct BingoCellView: View {
    let number:    Int
    let isMarked:  Bool
    let cellSize:  CGFloat
    let cellColor: Color
    let textColor: Color
    let markedCellColor: Color
    let markedCrossColor: Color
    let opacity:   Double
    let fontScale: Double
    let crossScale: Double

    var body: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: max(6, cellSize * 0.14), style: .continuous)
                .fill(cellBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: max(6, cellSize * 0.14), style: .continuous)
                        .stroke(cellBorder, lineWidth: isMarked ? 1.5 : 1)
                )

            // Number label
            Text("\(number)")
                .font(.system(size: max(10, cellSize * 0.30 * fontScale), weight: .bold, design: .rounded))
                .foregroundStyle(isMarked ? .white : textColor)
                .minimumScaleFactor(0.4)
                .lineLimit(1)

            // X overlay when marked
            if isMarked {
                Text("✕")
                    .font(.system(size: max(16, cellSize * 0.78 * crossScale), weight: .black, design: .rounded))
                    .foregroundStyle(markedCrossColor)
                    .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)
            }
        }
        .frame(width: cellSize, height: cellSize)
        .animation(.easeOut(duration: 0.08), value: isMarked)
    }

    private var cellBackground: AnyShapeStyle {
        if isMarked {
            return AnyShapeStyle(markedCellColor)
        }
        return AnyShapeStyle(cellColor.opacity(opacity))
    }

    private var cellBorder: Color {
        if isMarked { return markedCellColor.opacity(0.75) }
        return Color.white.opacity(0.14)
    }
}

