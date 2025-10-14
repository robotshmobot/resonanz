#if canImport(SwiftUI)
import SwiftUI
import UI

@main
struct ResonancePlaygroundApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
#else
@main
enum ResonancePlaygroundApp {
    static func main() {
        // The interactive app is unavailable on this platform.
    }
}
#endif
