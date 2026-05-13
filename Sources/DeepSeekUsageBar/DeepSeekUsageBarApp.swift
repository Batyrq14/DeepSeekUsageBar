import SwiftUI

@main
struct DeepSeekUsageBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No window — lives only in the menu bar.
        // Settings scene satisfies the SwiftUI requirement.
        Settings { EmptyView() }
    }
}
