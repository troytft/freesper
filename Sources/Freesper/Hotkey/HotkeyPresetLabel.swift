import SwiftUI

struct HotkeyPresetLabel: View {
  let preset: HotkeyPreset

  var text: Text {
    switch preset {
    case .rightOption: Text("hotkey.preset.right_option")
    case .leftOption: Text("hotkey.preset.left_option")
    case .leftControl: Text("hotkey.preset.left_control")
    case .fn: Text("hotkey.preset.fn")
    case .rightCommand: Text("hotkey.preset.right_command")
    case .rightShift: Text("hotkey.preset.right_shift")
    }
  }

  var body: some View { text }
}
