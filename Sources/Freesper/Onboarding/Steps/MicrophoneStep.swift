import SwiftUI

struct MicrophoneStep: View {
  let readiness: AppReadiness

  var body: some View {
    OnboardingStepChrome(
      systemImage: "mic.fill",
      title: Text("onboarding.microphone.title"),
      description: Text("onboarding.microphone.description")
    ) {
      VStack(spacing: 14) {
        actionView
        statusView
      }
    }
  }

  @ViewBuilder
  private var actionView: some View {
    switch readiness.mic {
    case .granted:
      EmptyView()
    case .notDetermined:
      Button("onboarding.microphone.allow_access") {
        Task { @MainActor in
          readiness.mic = await MicrophonePermission.request()
        }
      }
      .controlSize(.large)
      .buttonStyle(.borderedProminent)
    case .denied:
      VStack(spacing: 8) {
        Button("onboarding.microphone.open_settings") {
          SystemSettings.open(.microphone)
        }
        .controlSize(.large)
        .buttonStyle(.borderedProminent)
        Text("onboarding.microphone.settings_hint")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    }
  }

  @ViewBuilder
  private var statusView: some View {
    if readiness.mic == .granted {
      Label("onboarding.microphone.granted", systemImage: "checkmark.circle.fill")
        .foregroundStyle(.green)
        .font(.callout)
    }
  }
}
