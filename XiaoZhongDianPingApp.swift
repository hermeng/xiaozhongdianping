import SwiftUI

@main
struct XiaoZhongDianPingApp: App {
    @StateObject private var store = FoodRecordStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
