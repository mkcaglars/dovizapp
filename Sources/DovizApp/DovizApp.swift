import AppKit
import SwiftUI

@main
struct DovizApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = ConverterModel()

    var body: some Scene {
        MenuBarExtra {
            ContentView()
                .environmentObject(model)
        } label: {
            MenuBarLabel()
                .environmentObject(model)
        }
        .menuBarExtraStyle(.window)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Dock'ta simge gösterme; yalnızca menü çubuğunda yaşa.
        NSApp.setActivationPolicy(.accessory)
    }
}

/// Menü çubuğunda görünen etiket: simge ve isteğe bağlı olarak seçili kur.
struct MenuBarLabel: View {
    @EnvironmentObject private var model: ConverterModel

    var body: some View {
        if model.showRateInMenuBar, let text = model.menuBarText {
            Text(text)
        } else {
            Image(systemName: "turkishlirasign.circle")
        }
    }
}
