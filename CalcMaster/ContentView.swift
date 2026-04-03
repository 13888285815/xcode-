import SwiftUI

struct ContentView: View {
    @EnvironmentObject var calculator: CalculatorEngine
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var isCompact: Bool {
        verticalSizeClass == .compact || horizontalSizeClass == .compact
    }

    private var isIPad: Bool {
        horizontalSizeClass == .regular && verticalSizeClass == .regular
    }

    var body: some View {
        GeometryReader { geometry in
            if isIPad && geometry.size.width > 700 {
                iPadLayout
            } else {
                iPhoneLayout
            }
        }
        .sheet(isPresented: $calculator.showHistory) {
            HistoryView()
                .environmentObject(calculator)
        }
    }

    // MARK: - iPad Layout (Large screen)
    private var iPadLayout: some View {
        HStack(spacing: 0) {
            if calculator.isScientificMode {
                scientificKeyboard
                    .frame(width: 280)
                    .padding()
            }

            VStack(spacing: 0) {
                topBar
                displayArea
                modeToggle
                basicKeyboard
                Spacer(minLength: 0)
            }
            .padding()
        }
        .background(Color.primary.opacity(0.0).ignoresSafeArea())
    }

    // MARK: - iPhone Layout (Compact screen)
    private var iPhoneLayout: some View {
        VStack(spacing: 0) {
            topBar
            displayArea
            modeToggle

            if calculator.isScientificMode {
                scientificKeyboard
            }

            basicKeyboard

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .background(Color.primary.opacity(0.0).ignoresSafeArea())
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
            ScrollView(.horizontal, showsIndicators: false) {
                Text(calculator.expression)
                    .font(.system(.title3, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)

            Text(calculator.display)
                .font(.system(size: displayFontSize, weight: .light, design: .rounded))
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
        let spacing: CGFloat = isCompact ? 8 : 10
        let buttonHeight: CGFloat = isCompact ? 52 : 64

        return VStack(spacing: spacing) {
            HStack(spacing: spacing) {
                CalcButton(title: "AC", type: .function, minHeight: buttonHeight) { calculator.clear() }
                CalcButton(title: "⌫", type: .function, icon: "delete.left", minHeight: buttonHeight) { calculator.backspace() }
                CalcButton(title: "%", type: .function, minHeight: buttonHeight) { calculator.inputScientific("%") }
                CalcButton(title: "÷", type: .operator, minHeight: buttonHeight) { calculator.inputOperator("÷") }
            }
            HStack(spacing: spacing) {
                CalcButton(title: "7", minHeight: buttonHeight) { calculator.inputNumber("7") }
                CalcButton(title: "8", minHeight: buttonHeight) { calculator.inputNumber("8") }
                CalcButton(title: "9", minHeight: buttonHeight) { calculator.inputNumber("9") }
                CalcButton(title: "×", type: .operator, minHeight: buttonHeight) { calculator.inputOperator("×") }
            }
            HStack(spacing: spacing) {
                CalcButton(title: "4", minHeight: buttonHeight) { calculator.inputNumber("4") }
                CalcButton(title: "5", minHeight: buttonHeight) { calculator.inputNumber("5") }
                CalcButton(title: "6", minHeight: buttonHeight) { calculator.inputNumber("6") }
                CalcButton(title: "−", type: .operator, minHeight: buttonHeight) { calculator.inputOperator("-") }
            }
            HStack(spacing: spacing) {
                CalcButton(title: "1", minHeight: buttonHeight) { calculator.inputNumber("1") }
                CalcButton(title: "2", minHeight: buttonHeight) { calculator.inputNumber("2") }
                CalcButton(title: "3", minHeight: buttonHeight) { calculator.inputNumber("3") }
                CalcButton(title: "+", type: .operator, minHeight: buttonHeight) { calculator.inputOperator("+") }
            }
            HStack(spacing: spacing) {
                CalcButton(title: "0", minHeight: buttonHeight) { calculator.inputNumber("0") }
                CalcButton(title: ".", minHeight: buttonHeight) { calculator.inputNumber(".") }
                CalcButton(title: "=", type: .equals, minHeight: buttonHeight) { calculator.calculate() }
            }
        }
    }

    // MARK: - Scientific Keyboard
    private var scientificKeyboard: some View {
        let spacing: CGFloat = 8
        let buttonHeight: CGFloat = isCompact ? 36 : 42

        return VStack(spacing: spacing) {
            HStack(spacing: spacing) {
                SciButton(title: "xʸ", minHeight: buttonHeight) { calculator.inputScientific("xʸ") }
                SciButton(title: "√", minHeight: buttonHeight) { calculator.inputScientific("√") }
                SciButton(title: "x²", minHeight: buttonHeight) { calculator.inputScientific("x²") }
                SciButton(title: "x³", minHeight: buttonHeight) { calculator.inputScientific("x³") }
                SciButton(title: "1/x", minHeight: buttonHeight) { calculator.inputScientific("1/x") }
            }
            HStack(spacing: spacing) {
                SciButton(title: "sin", minHeight: buttonHeight) { calculator.inputScientific("sin") }
                SciButton(title: "cos", minHeight: buttonHeight) { calculator.inputScientific("cos") }
                SciButton(title: "tan", minHeight: buttonHeight) { calculator.inputScientific("tan") }
                SciButton(title: "log", minHeight: buttonHeight) { calculator.inputScientific("log") }
                SciButton(title: "ln", minHeight: buttonHeight) { calculator.inputScientific("ln") }
            }
            HStack(spacing: spacing) {
                SciButton(title: "π", minHeight: buttonHeight) { calculator.inputScientific("π") }
                SciButton(title: "e", minHeight: buttonHeight) { calculator.inputScientific("e") }
                SciButton(title: "!", minHeight: buttonHeight) { calculator.inputScientific("!") }
                SciButton(title: "|x|", minHeight: buttonHeight) { calculator.inputScientific("|x|") }
                SciButton(title: "10ˣ", minHeight: buttonHeight) { calculator.inputScientific("10ˣ") }
            }
            HStack(spacing: spacing) {
                SciButton(title: "eˣ", minHeight: buttonHeight) { calculator.inputScientific("eˣ") }
                SciButton(title: "asin", minHeight: buttonHeight) { calculator.inputScientific("asin") }
                SciButton(title: "acos", minHeight: buttonHeight) { calculator.inputScientific("acos") }
                SciButton(title: "atan", minHeight: buttonHeight) { calculator.inputScientific("atan") }
                SciButton(title: "rand", minHeight: buttonHeight) { calculator.inputScientific("rand") }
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
    var minHeight: CGFloat = 64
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
            .frame(maxWidth: .infinity, minHeight: minHeight)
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
    var minHeight: CGFloat = 42
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(.callout, design: .monospaced))
                .fontWeight(.medium)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, minHeight: minHeight)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.secondary.opacity(0.2))
                        .shadow(color: .black.opacity(0.05), radius: 1, y: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - ButtonType
enum ButtonType {
    case number
    case `operator`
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
        case .number: return Color.secondary.opacity(0.2)
        case .operator: return .orange
        case .function: return Color.secondary.opacity(0.3)
        case .equals: return .orange
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(CalculatorEngine())
}
