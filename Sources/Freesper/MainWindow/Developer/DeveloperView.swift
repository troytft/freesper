#if DEBUG

  import Sentry
  import SwiftUI

  struct DeveloperView: View {
    @State private var tool: Tool = .overlay

    enum Tool: CaseIterable, Identifiable {
      case overlay
      case diagnostics

      var id: Self { self }
    }

    var body: some View {
      VStack(spacing: 0) {
        Picker("developer.tool_picker", selection: $tool) {
          ForEach(Tool.allCases) { tool in
            DeveloperToolLabel(tool: tool).tag(tool)
          }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .padding(.horizontal, 20)
        .padding(.vertical, 12)

        Divider()

        Group {
          switch tool {
          case .overlay:
            OverlayPlayground()
          case .diagnostics:
            DiagnosticsPlayground()
          }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
  }

  private struct DiagnosticsPlayground: View {
    var body: some View {
      Form {
        Section("developer.diagnostics.crash_reporting") {
          LabeledContent("developer.diagnostics.sentry") {
            SentrySDK.isEnabled
              ? Text("developer.diagnostics.sentry_enabled")
              : Text("developer.diagnostics.sentry_disabled")
          }
          if !SentrySDK.isEnabled {
            Text("developer.diagnostics.sentry_setup_hint")
              .foregroundStyle(.secondary)
          }
          Button("developer.diagnostics.send_test_event") {
            SentrySDK.capture(message: "Test event from developer tools")
          }
          .disabled(!SentrySDK.isEnabled)
          Button("developer.diagnostics.crash", role: .destructive) {
            SentrySDK.crash()
          }
          .disabled(!SentrySDK.isEnabled)
          Text("developer.diagnostics.crash_hint")
            .foregroundStyle(.secondary)
        }
      }
      .formStyle(.grouped)
    }
  }

  struct OverlayPlayground: View {
    @State private var model = OverlayState(hotkeyPreset: .fn)
    @State private var animateLevels = true
    @State private var loudness: Loudness = .normal
    @State private var backgroundIsDark = true

    enum Loudness: CaseIterable, Identifiable {
      case quiet
      case normal
      case loud

      var id: Self { self }

      var peakRMS: Float {
        switch self {
        case .quiet: 0.03
        case .normal: 0.10
        case .loud: 0.35
        }
      }
    }

    private struct AnimationInputs: Equatable {
      // periphery:ignore - read via Equatable synthesis for `.task(id:)`
      var animate: Bool
      // periphery:ignore - read via Equatable synthesis for `.task(id:)`
      var loudness: Loudness
    }

    var body: some View {
      @Bindable var model = model
      VStack(spacing: 24) {
        preview

        Form {
          Section("developer.overlay.phase") {
            Picker("developer.overlay.phase", selection: $model.phase) {
              OverlayPhaseLabel(phase: .idle).tag(OverlayState.Phase.idle)
              OverlayPhaseLabel(phase: .hint).tag(OverlayState.Phase.hint)
              OverlayPhaseLabel(phase: .listening).tag(OverlayState.Phase.listening)
              OverlayPhaseLabel(phase: .transcribing).tag(OverlayState.Phase.transcribing)
              OverlayPhaseLabel(phase: .preparing).tag(OverlayState.Phase.preparing)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
          }

          Section("developer.overlay.hint") {
            Picker("developer.overlay.hotkey", selection: $model.hotkeyPreset) {
              ForEach(HotkeyPreset.allCases, id: \.self) { preset in
                HotkeyPresetLabel(preset: preset).tag(preset)
              }
            }
          }

          Section("developer.overlay.waveform") {
            Toggle("developer.overlay.animate_levels", isOn: $animateLevels)
            Picker("developer.overlay.loudness", selection: $loudness) {
              ForEach(Loudness.allCases) { value in
                LoudnessLabel(loudness: value).tag(value)
              }
            }
            .pickerStyle(.segmented)
          }

          Section("developer.overlay.preview") {
            Toggle("developer.overlay.dark_backdrop", isOn: $backgroundIsDark)
          }
        }
        .formStyle(.grouped)
      }
      .task(id: AnimationInputs(animate: animateLevels, loudness: loudness)) {
        guard animateLevels else {
          model.barIntensities = []
          return
        }
        var normalizer = WaveformNormalizer()
        let start = Date()
        while !Task.isCancelled {
          let elapsed = Date().timeIntervalSince(start)
          let rms = Self.fakeRMSWindow(elapsed: elapsed, peak: loudness.peakRMS)
          model.barIntensities = normalizer.intensities(forRecent: rms)
          try? await Task.sleep(for: .milliseconds(33))
        }
      }
    }

    private static func fakeRMSWindow(elapsed: TimeInterval, peak: Float) -> [Float] {
      let floor = peak * 0.15
      return (0..<WaveformView.barCount).map { index in
        let phase = elapsed * 4 + Double(index) * 0.42
        let envelope = sin(.pi * Double(index) / Double(WaveformView.barCount - 1))
        let unit = (sin(phase) + 1) / 2 * envelope
        return floor + Float(unit) * (peak - floor)
      }
    }

    private var preview: some View {
      OverlayView(model: model)
        .frame(
          width: OverlayMetrics.hostSize.width,
          height: OverlayMetrics.hostSize.height
        )
        .padding(.horizontal, 80)
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
        .background(backgroundIsDark ? Color.black : Color.white)
        .padding(.top, 16)
        .padding(.horizontal, 20)
    }
  }

#endif
