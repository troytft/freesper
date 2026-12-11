import SwiftUI

struct HotkeyModeLabel: View {
  let mode: HotkeyMode

  var title: Text {
    switch mode {
    case .holdOrDoublePress: Text("hotkey.mode.hold_or_double_press.title")
    case .hold: Text("hotkey.mode.hold.title")
    case .toggle: Text("hotkey.mode.toggle.title")
    }
  }

  var details: Text {
    switch mode {
    case .holdOrDoublePress: Text("hotkey.mode.hold_or_double_press.details")
    case .hold: Text("hotkey.mode.hold.details")
    case .toggle: Text("hotkey.mode.toggle.details")
    }
  }

  var body: some View {
    VStack(alignment: .leading) {
      title
      details.foregroundStyle(.secondary)
    }
  }
}
