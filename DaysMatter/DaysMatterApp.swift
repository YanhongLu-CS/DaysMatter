import SwiftUI

@main
struct DaysMatterApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = CountdownStore()

    var body: some Scene {
        MenuBarExtra {
            MenuBarView(store: store)
                .frame(width: 320)
        } label: {
            Text(store.menuBarTitle)
        }
        .menuBarExtraStyle(.window)

        Window("Events", id: "events") {
            EventListView(store: store)
                .frame(minWidth: 520, minHeight: 420)
        }
        .defaultSize(width: 620, height: 500)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}
