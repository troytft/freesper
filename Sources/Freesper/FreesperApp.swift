import OSLog
import SwiftUI

@main
struct FreesperApp: App {
  @State private var graph = AppGraph()
  @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

  var body: some Scene {
    MenuBarExtra {
      MenuBarMenu(graph: graph)
    } label: {
      MenuBarLabel(graph: graph, appDelegate: appDelegate)
    }
    .menuBarExtraStyle(.menu)

    Window("main_window.title", id: MainWindow.id) {
      MainWindowView(
        coordinator: graph.mainWindowCoordinator,
        preferences: graph.preferences,
        history: graph.history,
        deviceCatalog: graph.deviceCatalog,
        activationPolicy: graph.activationPolicy
      )
    }
    .defaultSize(width: 900, height: 600)
    .windowResizability(.contentMinSize)
    .commands {
      CommandGroup(replacing: .appSettings) {
        Button("main_window.settings_command") { graph.mainWindowCoordinator.open(.settings) }
          .keyboardShortcut(",")
      }
    }

    Window("onboarding.window.title", id: OnboardingWindow.id) {
      OnboardingView(
        coordinator: graph.onboardingCoordinator,
        readiness: graph.readiness,
        preferences: graph.preferences,
        modelManager: graph.modelManager,
        history: graph.history,
        activationPolicy: graph.activationPolicy
      )
    }
    .windowResizability(.contentSize)
  }
}

private struct MenuBarMenu: View {
  let graph: AppGraph

  var body: some View {
    if graph.preferences.hasCompletedOnboarding {
      let lastTranscript = graph.history.entries.first?.text
      Button("menu_bar.copy_last_transcript") {
        if let lastTranscript { PasteService.copyOnly(lastTranscript) }
      }
      .disabled(lastTranscript == nil)
      Button("menu_bar.history") { graph.mainWindowCoordinator.open(.history) }
      Divider()
      Button("menu_bar.settings") { graph.mainWindowCoordinator.open(.settings) }
    } else {
      Button("menu_bar.continue_setup") { graph.onboardingCoordinator.openFromMenu() }
    }
    Button("menu_bar.about") { graph.mainWindowCoordinator.open(.about) }
    Button("menu_bar.check_for_updates") { graph.updater.checkForUpdates() }
    Divider()
    Button("menu_bar.quit") { NSApplication.shared.terminate(nil) }
      .keyboardShortcut("q")
  }
}

/// Lives inside the menu bar `label:` slot — always present in the SwiftUI
/// view tree as long as the app is running. That makes it the right place to
/// publish `openWindow`/`dismissWindow` environment actions to the
/// window coordinators and to kick off the one-time bootstrap.
private struct MenuBarLabel: View {
  let graph: AppGraph
  let appDelegate: AppDelegate
  @Environment(\.openWindow) private var openWindow
  @Environment(\.dismissWindow) private var dismissWindow

  var body: some View {
    Image("MenuBarIcon")
      .onAppear {
        graph.onboardingCoordinator.openWindow = { openWindow(id: OnboardingWindow.id) }
        graph.onboardingCoordinator.dismissWindow = { dismissWindow(id: OnboardingWindow.id) }
        graph.mainWindowCoordinator.bind { openWindow(id: MainWindow.id) }
        appDelegate.onReopen = {
          if graph.onboardingCoordinator.needsOnboarding {
            graph.onboardingCoordinator.openFromMenu()
          } else {
            graph.mainWindowCoordinator.open(.history)
          }
        }
        graph.runOnce()
      }
  }
}
