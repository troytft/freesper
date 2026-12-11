import SwiftUI

struct AccessibilityStep: View {
  let readiness: AppReadiness

  var body: some View {
    OnboardingStepChrome(
      systemImage: "accessibility",
      title: Text("onboarding.accessibility.title"),
      description: Text("onboarding.accessibility.description")
    ) {
      VStack(spacing: 14) {
        actionView
        statusView
      }
    }
  }

  @ViewBuilder
  private var actionView: some View {
    if readiness.accessibility != .granted {
      VStack(spacing: 8) {
        Button("onboarding.accessibility.open_settings") {
          SystemSettings.open(.accessibility)
        }
        .controlSize(.large)
        .buttonStyle(.borderedProminent)
        Text("onboarding.accessibility.settings_hint")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    }
  }

  @ViewBuilder
  private var statusView: some View {
    if readiness.accessibility == .granted {
      Label("onboarding.accessibility.granted", systemImage: "checkmark.circle.fill")
        .foregroundStyle(.green)
        .font(.callout)
    } else {
      Label("onboarding.accessibility.waiting", systemImage: "hourglass")
        .foregroundStyle(.secondary)
        .font(.callout)
    }
  }
}
