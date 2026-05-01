import SwiftUI

@main
struct PhoneRecycleApp: App {
    // Shared instances for data and networking
    @StateObject private var dbManager = DatabaseManager.shared
    @StateObject private var locManager = LocalizationManager.shared
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(dbManager)
                .environmentObject(locManager)
                // Establish the "Liquid Glass" global tint and styling if needed
                .tint(Color(hex: "176968"))
        }
    }
}
