import SwiftUI

struct ContentView: View {
    @StateObject private var logic = CalculatorLogic()

    private let rows: [[CalcButton]] = [
        [.clear, .sign, .percent, .op(.divide)],
        [.digit("7"), .digit("8"), .digit("9"), .op(.multiply)],
        [.digit("4"), .digit("5"), .digit("6"), .op(.subtract)],
        [.digit("1"), .digit("2"), .digit("3"), .op(.add)],
        [.digit("0"), .dot, .equals]
    ]

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 16) {
                Spacer(minLength: 12)
                display
                keypad
            }
            .padding(16)
        }
    }

    private var display: some View {
        HStack {
            Spacer()
            Text(logic.state.display)
                .font(.system(size: 64, weight: .semibold, design: .rounded))
                .minimumScaleFactor(0.4)
                .lineLimit(1)
                .accessibilityIdentifier("display")
        }
        .padding(.vertical, 12)
    }

    private var keypad: some View {
        VStack(spacing: 12) {
            ForEach(0..<rows.count, id: \.self) { r in
                HStack(spacing: 12) {
                    ForEach(rows[r], id: \.self) { item in
                        buttonView(item)
                            .frame(height: 72)
                            .frame(width: width(for: item, inRow: rows[r]))
                            .background(background(for: item))
                            .foregroundStyle(foreground(for: item))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .contentShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
        }
    }

    private func width(for item: CalcButton, inRow row: [CalcButton]) -> CGFloat? {
        if item == .digit("0") && row.contains(.digit("0")) && row.count == 3 {
            // Make "0" span two cells in the last row
            return nil // use flexible width; HStack spacing takes care
        }
        return nil
    }

    @ViewBuilder
    private func buttonView(_ b: CalcButton) -> some View {
        Button(action: { tap(b) }) {
            Text(b.title)
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
        }
    }

    private func background(for b: CalcButton) -> Color {
        if b.isAccent { return Color.orange }
        if b.isSecondary { return Color(.tertiarySystemFill) }
        return Color(.secondarySystemBackground)
    }

    private func foreground(for b: CalcButton) -> Color {
        if b.isAccent { return .white }
        return Color.primary
    }

    private func tap(_ b: CalcButton) {
        switch b {
        case .digit(let d): logic.inputDigit(d)
        case .dot: logic.inputDot()
        case .sign: logic.toggleSign()
        case .percent: logic.percent()
        case .equals: logic.equals()
        case .clear: logic.clear()
        case .op(let op): logic.setOperation(op)
        }
    }
}

#Preview {
    ContentView()
}
