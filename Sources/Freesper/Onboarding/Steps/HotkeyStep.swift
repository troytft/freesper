import SwiftUI

struct HotkeyStep: View {
  @Bindable var preferences: Preferences

  var body: some View {
    OnboardingStepChrome(
      systemImage: "keyboard",
      title: Text("onboarding.hotkey.title"),
      description: Text("onboarding.hotkey.description")
    ) {
      Picker("onboarding.hotkey.picker", selection: $preferences.hotkeyPreset) {
        ForEach(HotkeyPreset.allCases, id: \.self) { preset in
          HotkeyPresetLabel(preset: preset).tag(preset)
        }
      }
      .pickerStyle(.menu)
      .frame(maxWidth: 360)
    }
  }
}
