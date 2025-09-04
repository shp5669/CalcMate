import SwiftUI

enum CalcButton: Hashable {
    case digit(String)
    case dot
    case op(CalcOp)
    case equals
    case clear
    case sign
    case percent

    var title: String {
        switch self {
        case .digit(let d): return d
        case .dot: return "."
        case .op(let op):
            switch op {
            case .add: return "+"
            case .subtract: return "−"
            case .multiply: return "×"
            case .divide: return "÷"
            }
        case .equals: return "="
        case .clear: return "AC"
        case .sign: return "±"
        case .percent: return "%"
        }
    }

    var isAccent: Bool {
        if case .op = self { return true }
        return self == .equals
    }

    var isSecondary: Bool {
        switch self {
        case .clear, .sign, .percent: return true
        default: return false
        }
    }
}

struct CalcButtonStyle: ButtonStyle {
    let wide: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.secondarySystemBackground))
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
    }
}
