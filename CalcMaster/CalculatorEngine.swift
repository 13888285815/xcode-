import Foundation

class CalculatorEngine: ObservableObject {
    @Published var display = "0"
    @Published var expression = ""
    @Published var history: [HistoryEntry] = []
    @Published var showHistory = false
    @Published var isScientificMode = false
    @Published var isError = false
    @Published var degreesMode = true

    private var currentInput = ""
    private var lastResult: Double?
    private var justCalculated = false

    func inputNumber(_ number: String) {
        if justCalculated {
            currentInput = ""
            display = ""
            justCalculated = false
        }
        if number == "." && currentInput.contains(".") { return }
        if currentInput == "0" && number != "." {
            currentInput = number
        } else {
            currentInput += number
        }
        display = currentInput
    }

    func inputOperator(_ op: String) {
        justCalculated = false
        currentInput = ""

        let displayOp: String
        switch op {
        case "+": displayOp = " + "
        case "-": displayOp = " − "
        case "×": displayOp = " × "
        case "÷": displayOp = " ÷ "
        default: displayOp = " \(op) "
        }

        expression += display + displayOp
        display = "0"
    }

    func inputScientific(_ funcName: String) {
        justCalculated = false

        guard let value = Double(display) else { return }
        var result: Double = 0
        var expr = ""
        let angleValue = degreesMode ? value * .pi / 180.0 : value

        switch funcName {
        case "sin":
            result = sin(angleValue)
            expr = "sin(\(formatNumber(value)))"
        case "cos":
            result = cos(angleValue)
            expr = "cos(\(formatNumber(value)))"
        case "tan":
            result = tan(angleValue)
            expr = "tan(\(formatNumber(value)))"
        case "asin":
            let val = asin(value)
            result = degreesMode ? val * 180 / .pi : val
            expr = "asin(\(formatNumber(value)))"
        case "acos":
            let val = acos(value)
            result = degreesMode ? val * 180 / .pi : val
            expr = "acos(\(formatNumber(value)))"
        case "atan":
            let val = atan(value)
            result = degreesMode ? val * 180 / .pi : val
            expr = "atan(\(formatNumber(value)))"
        case "log":
            result = log10(value)
            expr = "log(\(formatNumber(value)))"
        case "ln":
            result = log(value)
            expr = "ln(\(formatNumber(value)))"
        case "√":
            result = sqrt(value)
            expr = "√(\(formatNumber(value)))"
        case "x²":
            result = value * value
            expr = "(\(formatNumber(value)))²"
        case "x³":
            result = value * value * value
            expr = "(\(formatNumber(value)))³"
        case "xʸ":
            expression = display + " ^ "
            display = "0"
            currentInput = ""
            return
        case "1/x":
            result = 1.0 / value
            expr = "1/(\(formatNumber(value)))"
        case "±":
            if currentInput.starts(with: "-") {
                currentInput.removeFirst()
            } else if currentInput != "0" {
                currentInput = "-" + currentInput
            }
            display = currentInput
            return
        case "%":
            result = value / 100.0
            expr = "(\(formatNumber(value)))%"
        case "π":
            currentInput = String(format: "%.10f", Double.pi)
            display = "3.1415926536"
            return
        case "e":
            currentInput = String(format: "%.10f", M_E)
            display = "2.7182818285"
            return
        case "!":
            result = factorial(Int(value))
            expr = "\(formatNumber(value))!"
        case "|x|":
            result = abs(value)
            expr = "|\(formatNumber(value))|"
        case "10ˣ":
            result = pow(10, value)
            expr = "10^(\(formatNumber(value)))"
        case "eˣ":
            result = exp(value)
            expr = "e^(\(formatNumber(value)))"
        case "rand":
            result = Double.random(in: 0...1)
            expr = "rand()"
        default:
            return
        }

        let formattedResult = formatResult(result)
        expression = expr + " ="
        addHistory(expression: expr, result: formattedResult)
        display = formattedResult
        currentInput = formattedResult
        lastResult = result
        justCalculated = true
    }

    func calculate() {
        let fullExpression = expression + display
        guard !fullExpression.isEmpty else { return }

        var expr = fullExpression
            .replacingOccurrences(of: " ÷ ", with: "/")
            .replacingOccurrences(of: " × ", with: "*")
            .replacingOccurrences(of: " − ", with: "-")
            .replacingOccurrences(of: " + ", with: "+")
            .replacingOccurrences(of: " ^ ", with: "**")

        expr = expr.replacingOccurrences(of: "π", with: String(Double.pi))

        let result = evaluateExpression(expr)

        if let result = result, result.isFinite {
            let formatted = formatResult(result)
            addHistory(expression: fullExpression, result: formatted)
            expression = fullExpression + " ="
            display = formatted
            currentInput = formatted
            lastResult = result
            justCalculated = true
            isError = false
        } else {
            display = "Error"
            isError = true
            justCalculated = true
        }
    }

    private func evaluateExpression(_ expr: String) -> Double? {
        if expr.contains("**") {
            let parts = expr.components(separatedBy: "**")
            if parts.count == 2, let base = Double(parts[0].trimmingCharacters(in: .whitespaces)),
               let exp = Double(parts[1].trimmingCharacters(in: .whitespaces)) {
                return pow(base, exp)
            }
        }

        let allowedChars = CharacterSet(charactersIn: "0123456789.+-*/() ")
        guard expr.unicodeScalars.allSatisfy({ allowedChars.contains($0) }) else {
            return nil
        }

        do {
            let nsExpr = try NSExpression(format: expr)
            return nsExpr.expressionValue(with: nil, context: nil) as? Double
        } catch {
            return nil
        }
    }

    func clear() {
        display = "0"
        expression = ""
        currentInput = ""
        lastResult = nil
        justCalculated = false
        isError = false
    }

    func backspace() {
        if justCalculated { return }
        if !currentInput.isEmpty {
            currentInput.removeLast()
            display = currentInput.isEmpty ? "0" : currentInput
        }
    }

    private func addHistory(expression: String, result: String) {
        let entry = HistoryEntry(
            expression: expression,
            result: result,
            timestamp: Date()
        )
        history.insert(entry, at: 0)
        if history.count > 50 { history.removeLast() }
    }

    func clearHistory() {
        history.removeAll()
    }

    func useHistoryResult(_ result: String) {
        display = result
        currentInput = result
        showHistory = false
        justCalculated = true
    }

    private func factorial(_ n: Int) -> Double {
        if n < 0 { return 0 }
        if n <= 1 { return 1 }
        var result: Double = 1
        for i in 2...n { result *= Double(i) }
        return result
    }

    private func formatNumber(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(value))
        }
        return String(value)
    }

    func formatResult(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 && abs(value) < 1e15 {
            return String(format: "%.0f", value)
        }
        if abs(value) >= 1e15 || (abs(value) < 1e-6 && value != 0) {
            return String(format: "%.6e", value)
        }
        let formatted = String(format: "%.10f", value)
        return formatted.trimmingCharacters(in: CharacterSet(charactersIn: "0"))
            .trimmingCharacters(in: CharacterSet(charactersIn: "."))
    }
}

struct HistoryEntry {
    let expression: String
    let result: String
    let timestamp: Date
}
