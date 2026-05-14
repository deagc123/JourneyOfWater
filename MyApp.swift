import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    BackgroundMusicPlayer.shared.start()
                }
        }
    }
}
