import KombuchaCore
import SwiftUI

struct MenuBarLabel: View {
    let model: AppModel
    @AppStorage(SettingsStore.Key.showPercentageInMenuBar) private var showPercentage = false
    @AppStorage(SettingsStore.Key.showTimeLeftInMenuBar) private var showTimeLeft = false
    @AppStorage(SettingsStore.Key.showTemperatureInMenuBar) private var showTemperature = false
    @Environment(\.openWindow) private var openWindow
    @Environment(\.openSettings) private var openSettings
    // The text is redrawn only when a value changes, so a switch of the Temperature setting is followed here.
    @State private var unit = TemperatureUnit.current

    var body: some View {
        let icon = MenuBarIcon.make(snapshot: model.snapshot, supported: model.verdict == .supported)
        HStack(spacing: 2) {
            Image(nsImage: MenuBarIconImage.make(icon))
                .renderingMode(.template)
            let fields = Copy.MenuBarFields(percentage: showPercentage, timeLeft: showTimeLeft,
                                            temperature: showTemperature)
            if let text = Copy.menuBarText(model.snapshot, fields: fields, unit: unit) {
                Text(text)
                    .monospacedDigit()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Copy.menuBarAccessibilityLabel(PanelState.make(snapshot: model.snapshot, verdict: model.verdict)))
        .onReceive(NotificationCenter.default.publisher(for: NSLocale.currentLocaleDidChangeNotification)
            .receive(on: RunLoop.main)) { _ in
            unit = .current
        }
        .task(id: model.welcomePending) {
            guard model.welcomePending else { return }
            openWindow(id: WelcomeView.windowID)
        }
        .onAppear {
            // The only view that exists from launch, so the only place to hand the model a working
            // `openSettings` — a notification click has no view of its own to read it from.
            model.openSettingsAction = { openSettings() }
        }
    }
}
