import Foundation

enum CalcOp {
    case add, subtract, multiply, divide
}

struct CalculatorState {
    var display: String = "0"
    var accumulator: Decimal? = nil
    var pendingOp: CalcOp? = nil
    var isTyping: Bool = false
    var lastInputWasEquals: Bool = false
    var lastOperand: Decimal? = nil
}

final class CalculatorLogic: ObservableObject {
    @Published private(set) var state = CalculatorState()

    // MARK: - Public API
    func inputDigit(_ d: String) {
        if state.lastInputWasEquals {
            // Start fresh after equals
            state = CalculatorState(display: d == "0" ? "0" : d, isTyping: d != "0")
            return
        }

        if state.isTyping {
            if d == "0" && state.display == "0" { return }
            if state.display.count >= 12 { return } // simple length guard
            state.display = (state.display == "0") ? d : (state.display + d)
        } else {
            state.display = d
            state.isTyping = true
        }
    }

    func inputDot() {
        if state.lastInputWasEquals {
            state = CalculatorState(display: "0.", isTyping: true)
            return
        }
        if !state.display.contains(".") {
            state.display += "."
            state.isTyping = true
        }
    }

    func toggleSign() {
        guard var val = Decimal(string: state.display) else { return }
        val *= -1
        state.display = format(val)
    }

    func percent() {
        guard let val = Decimal(string: state.display) else { return }
        let result = val / 100
        state.display = format(result)
        state.isTyping = false
    }

    func clear() {
        state = CalculatorState()
    }

    func setOperation(_ op: CalcOp) {
        let input = Decimal(string: state.display) ?? 0
        if let pending = state.pendingOp, let acc = state.accumulator, state.isTyping {
            // chain operations: compute previous first
            let result = compute(pending, acc, input)
            state.accumulator = result
            state.display = format(result)
        } else if state.accumulator == nil {
            state.accumulator = input
        }
        state.pendingOp = op
        state.isTyping = false
        state.lastInputWasEquals = false
    }

    func equals() {
        let current = Decimal(string: state.display) ?? 0
        if let pending = state.pendingOp {
            let a = state.accumulator ?? 0
            let b: Decimal
            if state.lastInputWasEquals, let last = state.lastOperand {
                b = last
            } else {
                b = current
                state.lastOperand = current
            }
            let result = compute(pending, a, b)
            state.display = format(result)
            state.accumulator = result
            state.isTyping = false
            state.lastInputWasEquals = true
        } else {
            // no op pending; just normalize formatting
            state.display = format(current)
        }
    }

    // MARK: - Helpers
    private func compute(_ op: CalcOp, _ a: Decimal, _ b: Decimal) -> Decimal {
        switch op {
        case .add: return a + b
        case .subtract: return a - b
        case .multiply: return a * b
        case .divide:
            if b == 0 { return 0 } // simple guard against NaN/inf
            return a / b
        }
    }

    private func format(_ val: Decimal) -> String {
        // Trim trailing zeros while keeping up to 8 fractional digits
        let ns = val as NSDecimalNumber
        let f = NumberFormatter()
        f.minimumIntegerDigits = 1
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = 8
        f.numberStyle = .decimal
        f.decimalSeparator = "."
        return f.string(from: ns) ?? "\(val)"
    }
}
