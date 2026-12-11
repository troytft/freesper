import SwiftUI

struct TryItStep: View {
  let preferences: Preferences
  let history: DictationHistoryStore

  // TextEditor needs a binding; nothing reads this value — the field
  // exists only to receive the simulated paste from PasteService.
  @State private var sandboxText: String = ""
  @State private var didDictate: Bool = false
  @FocusState private var isFocused: Bool

  var body: some View {
    OnboardingStepChrome(
      systemImage: "waveform",
      title: Text("onboarding.try_it.title"),
      description: Text(
        "onboarding.try_it.description \(HotkeyPresetLabel(preset: preferences.hotkeyPreset).text)"
      )
    ) {
      VStack(spacing: 10) {
        TextEditor(text: $sandboxText)
          .font(.body)
          .focused($isFocused)
          .frame(minHeight: 120, maxHeight: 160)
          .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
              .strokeBorder(Color.secondary.opacity(0.3), lineWidth: 1)
          )
          .frame(maxWidth: 420)

        if didDictate {
          Label("onboarding.try_it.got_it", systemImage: "checkmark.circle.fill")
            .foregroundStyle(.green)
            .font(.callout)
        }
      }
    }
    .onAppear {
      isFocused = true
    }
    .onChange(of: history.entries.first?.id) { _, newestID in
      if newestID != nil {
        didDictate = true
      }
    }
  }
}
