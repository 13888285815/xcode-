import SwiftUI

@main
struct CalculatorApp: App {
    @StateObject private var calculator = CalculatorEngine()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(calculator)
        }
    }
}
