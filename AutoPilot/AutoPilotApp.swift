import SwiftUI

@main
struct AutoPilotApp: App {
    @StateObject private var store = VehicleStore()
    @AppStorage("darkMode") private var darkMode = false
    var body: some Scene {
        WindowGroup {
            LaunchScreenView()
                .environmentObject(store)
                .preferredColorScheme(darkMode ? .dark : .light)
        }
    }
}
