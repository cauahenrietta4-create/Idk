import SwiftUI

@main
struct ShadowHubApp: App {
    var body: some Scene {
        WindowGroup {
            CatalogoView()
                .preferredColorScheme(.dark)
                .tint(Color(red: 0.62, green: 0.46, blue: 1.0))
        }
    }
}
