import SwiftUI

struct ModelStep: View {
  let readiness: AppReadiness
  let modelManager: ModelManager

  var body: some View {
    OnboardingStepChrome(
      systemImage: "arrow.down.circle",
      title: Text("onboarding.model.title"),
      description: Text("onboarding.model.description")
    ) {
      VStack(spacing: 14) {
        statusView
        actionView
      }
      .frame(maxWidth: 360)
    }
  }

  @ViewBuilder
  private var actionView: some View {
    if case .failed = readiness.model {
      Button("onboarding.model.retry") { modelManager.retry() }
        .controlSize(.large)
        .buttonStyle(.borderedProminent)
    }
  }

  @ViewBuilder
  private var statusView: some View {
    switch readiness.model {
    case .notDownloaded:
      progressBar(value: 0, label: Text("onboarding.model.starting"))
    case .downloading(let progress):
      progressBar(value: progress, label: Text("onboarding.model.progress \(percent(progress))"))
    case .preparing:
      HStack(spacing: 10) {
        ProgressView()
          .controlSize(.small)
        Text("onboarding.model.preparing")
          .font(.callout)
          .foregroundStyle(.secondary)
      }
    case .failed(let error):
      ModelErrorLabel(error: error)
        .font(.callout)
        .foregroundStyle(.red)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    case .ready:
      Label("onboarding.model.ready", systemImage: "checkmark.circle.fill")
        .foregroundStyle(.green)
        .font(.callout)
    }
  }

  private func progressBar(value: Double, label: Text) -> some View {
    HStack(spacing: 10) {
      ProgressView(value: max(0, min(1, value)))
        .progressViewStyle(.linear)
      label
        .font(.callout.monospacedDigit())
        .foregroundStyle(.secondary)
        .frame(minWidth: 44, alignment: .trailing)
    }
  }

  private func percent(_ fraction: Double) -> Int {
    let clamped = max(0, min(1, fraction))
    return Int((clamped * 100).rounded())
  }
}
