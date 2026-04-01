import SwiftUI

struct ContentView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    
    var body: some View {
        ZStack {
            // Background
            Color.bg
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top bar
                topBar
                
                // Display area
                displayArea
                
                // Toggle scientific mode
                modeToggle
                
                // Calculator buttons
                if calculator.isScientificMode {
                    scientificKeyboard
                }
                
                basicKeyboard
                
                Spacer(minLength: 0)
                    .frame(height: 8)
            }
            .padding(.horizontal, 12)
        }
        .sheet(isPresented: $calculator.showHistory) {
            HistoryView()
                .environmentObject(calculator)
        }
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            Button(action: { calculator.showHistory = true }) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Text("CalcMaster")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            Button(action: { calculator.degreesMode.toggle() }) {
                Text(calculator.degreesMode ? "DEG" : "RAD")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 8)
        .padding(.bottom, 4)
    }
    
    // MARK: - Display Area
    private var displayArea: some View {
        VStack(alignment: .trailing, spacing: 6) {
            // Expression
            ScrollView(.horizontal, showsIndicators: false) {
                Text(calculator.expression)
                    .font(.system(.title3, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            
            // Main display
            Text(calculator.display)
                .font(.system(size: displayFontSize, design: .rounded, weight: .light))
                .foregroundStyle(calculator.isError ? .red : .primary)
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .id(calculator.display)
                .animation(.easeInOut(duration: 0.15), value: calculator.display)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
    }
    
    private var displayFontSize: CGFloat {
        let count = calculator.display.count
        if count <= 9 { return 56 }
        if count <= 14 { return 42 }
        return 32
    }
    
    // MARK: - Mode Toggle
    private var modeToggle: some View {
        HStack {
            Spacer()
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    calculator.isScientificMode.toggle()
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "function")
                        .font(.caption)
                    Text(calculator.isScientificMode ? "基础" : "科学")
                        .font(.caption.bold())
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    LinearGradient(colors: [.orange, .pink], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: Capsule()
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, 8)
    }
    
    // MARK: - Basic Keyboard
    private var basicKeyboard: some View {
        VStack(spacing: 10) {
            // Row 1: AC, ±, %, ÷
            HStack(spacing: 10) {
                CalcButton("AC", type: .function) { calculator.clear() }
                CalcButton("⌫", type: .function, icon: "delete.left") { calculator.backspace() }
                CalcButton("%", type: .function) { calculator.inputScientific("%") }
                CalcButton("÷", type: .operator) { calculator.inputOperator("÷") }
            }
            
            // Row 2: 7, 8, 9, ×
            HStack(spacing: 10) {
                CalcButton("7") { calculator.inputNumber("7") }
                CalcButton("8") { calculator.inputNumber("8") }
                CalcButton("9") { calculator.inputNumber("9") }
                CalcButton("×", type: .operator) { calculator.inputOperator("×") }
            }
            
            // Row 3: 4, 5, 6, −
            HStack(spacing: 10) {
                CalcButton("4") { calculator.inputNumber("4") }
                CalcButton("5") { calculator.inputNumber("5") }
                CalcButton("6") { calculator.inputNumber("6") }
                CalcButton("−", type: .operator) { calculator.inputOperator("-") }
            }
            
            // Row 4: 1, 2, 3, +
            HStack(spacing: 10) {
                CalcButton("1") { calculator.inputNumber("1") }
                CalcButton("2") { calculator.inputNumber("2") }
                CalcButton("3") { calculator.inputNumber("3") }
                CalcButton("+", type: .operator) { calculator.inputOperator("+") }
            }
            
            // Row 5: 0, ., =
            HStack(spacing: 10) {
                CalcButton("0") { calculator.inputNumber("0") }
                CalcButton(".") { calculator.inputNumber(".") }
                CalcButton("=", type: .equals) { calculator.calculate() }
            }
        }
    }
    
    // MARK: - Scientific Keyboard
    private var scientificKeyboard: some View {
        VStack(spacing: 8) {
            // Row 1
            HStack(spacing: 8) {
                SciButton("xʸ") { calculator.inputScientific("xʸ") }
                SciButton("√") { calculator.inputScientific("√") }
                SciButton("x²") { calculator.inputScientific("x²") }
                SciButton("x³") { calculator.inputScientific("x³") }
                SciButton("1/x") { calculator.inputScientific("1/x") }
            }
            // Row 2
            HStack(spacing: 8) {
                SciButton("sin") { calculator.inputScientific("sin") }
                SciButton("cos") { calculator.inputScientific("cos") }
                SciButton("tan") { calculator.inputScientific("tan") }
                SciButton("log") { calculator.inputScientific("log") }
                SciButton("ln") { calculator.inputScientific("ln") }
            }
            // Row 3
            HStack(spacing: 8) {
                SciButton("π") { calculator.inputScientific("π") }
                SciButton("e") { calculator.inputScientific("e") }
                SciButton("!") { calculator.inputScientific("!") }
                SciButton("|x|") { calculator.inputScientific("|x|") }
                SciButton("10ˣ") { calculator.inputScientific("10ˣ") }
            }
            // Row 4
            HStack(spacing: 8) {
                SciButton("eˣ") { calculator.inputScientific("eˣ") }
                SciButton("asin") { calculator.inputScientific("asin") }
                SciButton("acos") { calculator.inputScientific("acos") }
                SciButton("atan") { calculator.inputScientific("atan") }
                SciButton("rand") { calculator.inputScientific("rand") }
            }
        }
        .padding(.bottom, 4)
    }
}

// MARK: - CalcButton
struct CalcButton: View {
    let title: String
    var type: ButtonType = .number
    var icon: String? = nil
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Group {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.title2)
                } else {
                    Text(title)
                        .font(.title2.weight(.medium))
                }
            }
            .foregroundStyle(type.foregroundColor)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(type.backgroundColor)
                    .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(0.97)
    }
}

// MARK: - SciButton
struct SciButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(.callout, design: .monospaced, weight: .medium))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, minHeight: 38)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(.systemGray5))
                        .shadow(color: .black.opacity(0.05), radius: 1, y: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - ButtonType
enum ButtonType {
    case number
    case operator
    case function
    case equals
    
    var foregroundColor: Color {
        switch self {
        case .number: return .primary
        case .operator: return .white
        case .function: return .primary
        case .equals: return .white
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .number: return Color(.systemGray5)
        case .operator: return .orange
        case .function: return Color(.systemGray4)
        case .equals: return Color.orange
        }
    }
}

// MARK: - Color Extension
extension Color {
    static let bg = Color(nsColor: .systemBackground)
}

// MARK: - Preview
#Preview {
    ContentView()
        .environmentObject(CalculatorEngine())
        .frame(width: 400, height: 700)
}
