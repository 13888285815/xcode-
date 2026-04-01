import Foundation

// MARK: - Calculator Engine
class CalculatorEngine: ObservableObject {
    @Published var display = "0"
    @Published var expression = ""
    @Published var history: [HistoryEntry] = []
    @Published var showHistory = false
    @Published var isScientificMode = false
    @Published var isError = false
    @Published var degreesMode = true // true = degrees, false = radians
    
    private var currentInput = ""
    private var lastResult: Double?
    private var justCalculated = false
    
    // MARK: - Number Input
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
        isScientificMode ? (expression = display) : ()
    }
    
    // MARK: - Basic Operations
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
    
    // MARK: - Scientific Functions
    func inputScientific(_ func: String) {
        justCalculated = false
        
        guard let value = Double(display) else { return }
        var result: Double = 0
        var expr = ""
        let angleValue = degreesMode ? value * .pi / 180.0 : value
        
        switch `func` {
        case "sin":
            result = sin(angleValue)
            expr = "sin(\(formatNumber(value))°)"
        case "cos":
            result = cos(angleValue)
            expr = "cos(\(formatNumber(value))°)"
        case "tan":
            result = tan(angleValue)
            expr = "tan(\(formatNumber(value))°)"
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
            if isScientificMode { expression = display }
            return
        case "%":
            result = value / 100.0
            expr = "(\(formatNumber(value)))%"
        case "π":
            currentInput = String(format: "%.10f", Double.pi)
            display = "π"
            expression = display
            return
        case "e":
            currentInput = String(format: "%.10f", M_E)
            display = "e"
            expression = display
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
    
    // MARK: - Calculate
    func calculate() {
        let fullExpression = expression + display
        guard !fullExpression.isEmpty else { return }
        
        // Replace display operators with computable ones
        var expr = fullExpression
            .replacingOccurrences(of: " ÷ ", with: "/")
            .replacingOccurrences(of: " × ", with: "*")
            .replacingOccurrences(of: " − ", with: "-")
            .replacingOccurrences(of: " + ", with: "+")
            .replacingOccurrences(of: " ^ ", with: "**")
        
        // Handle constants
        expr = expr.replacingOccurrences(of: "π", with: String(Double.pi))
        expr = expr.replacingOccurrences(of: "e", with: String(M_E))
        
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
    
    // MARK: - Expression Evaluator (using NSExpression)
    private func evaluateExpression(_ expr: String) -> Double? {
        // Use NSExpression for safe evaluation
        guard let nsExpr = NSExpression(format: expr.replacingOccurrences(of: "**", with: "**")) else {
            return nil
        }
        
        // Replace ** with pow function for NSExpression compatibility
        var mutableExpr = expr
        if mutableExpr.contains("**") {
            // Simple power evaluation
            return evaluateWithPower(mutableExpr)
        }
        
        // Check for unsupported characters in NSExpression
        let allowedChars = CharacterSet(charactersIn: "0123456789.+-*/() ")
        if mutableExpr.unicodeScalars.allSatisfy({ allowedChars.contains($0) }) {
            if let result = nsExpr.expressionValue(with: nil, context: nil) as? Double {
                return result
            }
        }
        
        return evaluateWithPower(mutableExpr)
    }
    
    private func evaluateWithPower(_ expr: String) -> Double? {
        // Handle ** operator
        let parts = expr.components(separatedBy: "**")
        if parts.count == 2, let base = Double(parts[0].trimmingCharacters(in: .whitespaces)),
           let exp = Double(parts[1].trimmingCharacters(in: .whitespaces)) {
            return pow(base, exp)
        }
        
        // Fallback: try NSExpression without **
        let cleanExpr = expr.replacingOccurrences(of: "**", with: "")
        guard let nsExpr = NSExpression(format: cleanExpr) else { return nil }
        return nsExpr.expressionValue(with: nil, context: nil) as? Double
    }
    
    // MARK: - Clear & Backspace
    func clear() {
        display = "0"
        expression = ""
        currentInput = ""
        lastResult = nil
        justCalculated = false
        isError = false
    }
    
    func clearEntry() {
        display = "0"
        currentInput = ""
    }
    
    func backspace() {
        if justCalculated { return }
        if !currentInput.isEmpty {
            currentInput.removeLast()
            display = currentInput.isEmpty ? "0" : currentInput
        }
        if isScientificMode { expression = display }
    }
    
    // MARK: - History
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
    
    // MARK: - Helpers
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
        if value == Double.pi { return "π" }
        if value == M_E { return "e" }
        
        if value.truncatingRemainder(dividingBy: 1) == 0 && abs(value) < 1e15 {
            return String(format: "%.0f", value)
        }
        
        if abs(value) >= 1e15 || (abs(value) < 1e-6 && value != 0) {
            return String(format: "%.6e", value)
        }
        
        // Remove trailing zeros
        let formatted = String(format: "%.10f", value)
        return formatted.trimmingCharacters(in: CharacterSet(charactersIn: "0"))
            .trimmingCharacters(in: CharacterSet(charactersIn: "."))
    }
}

// MARK: - History Entry
struct HistoryEntry: Identifiable, Codable {
    let id = UUID()
    let expression: String
    let result: String
    let timestamp: Date
}
