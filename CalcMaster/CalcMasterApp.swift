import SwiftUI

@main
struct CalcMasterApp: App {
    @StateObject private var calculator = CalculatorEngine()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(calculator)
        }
    }
}
