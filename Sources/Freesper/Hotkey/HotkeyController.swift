import AppKit
import OSLog

@MainActor
final class HotkeyController {
  private let log: Logger
  private let preferences: Preferences
  private let dictation: DictationCoordinator
  private let readiness: AppReadiness
  private let monitor: HotkeyMonitor

  private enum State: Equatable {
    case idle
    case pressed(since: ContinuousClock.Instant)
    case awaitingSecondPress(timeout: Task<Void, Never>)
    case secondPress(since: ContinuousClock.Instant)
    case latched
    case stopPress
  }

  private static let shortPressLimit: Duration = .milliseconds(250)
  private static let secondPressWindow: Duration = .milliseconds(400)

  private var state: State = .idle {
    willSet {
      if case .awaitingSecondPress(let timeout) = state {
        timeout.cancel()
      }
    }
  }

  init(
    preferences: Preferences,
    dictation: DictationCoordinator,
    readiness: AppReadiness,
    log: Logger
  ) {
    self.preferences = preferences
    self.dictation = dictation
    self.readiness = readiness
    self.log = log
    self.monitor = HotkeyMonitor(log: log)
  }

  /// `CGEvent.tapCreate` returns nil for a process the OS hasn't yet linked
  /// to its TCC entry, which on first launch happens *after* the
  /// `AXIsProcessTrustedWithOptions` call in bootstrap — so the tap is only
  /// installed once accessibility is granted. The accessibility observer
  /// below picks it back up the moment readiness flips.
  func register() {
    monitor.onDown = { [weak self] in self?.handleDown() }
    monitor.onUp = { [weak self] in self?.handleUp() }
    monitor.onCancel = { [weak self] in self?.handleCancel() }
    applyPreset()
    startTapIfAllowed()
    observePreferences()
    observeAccessibility()
  }

  /// Idempotent: `monitor.start()` short-circuits when the tap is already
  /// installed. We gate on accessibility because `tapCreate` will silently
  /// fail (return nil) without it, leaving us in a state that looks
  /// installed-but-broken to anyone reading `monitor.isRunning`.
  private func startTapIfAllowed() {
    guard readiness.accessibility == .granted else {
      log.info("[hotkey] tap start skipped — accessibility not granted")
      return
    }
    let started = monitor.start()
    log.info(
      "[hotkey] tap start preset=\(self.preferences.hotkeyPreset.rawValue, privacy: .public) running=\(started, privacy: .public)"
    )
  }

  // MARK: - Triggers

  private func handleDown() {
    dropStateIfRecordingEnded()
    switch state {
    case .idle:
      let pressedAt = ContinuousClock.now
      dictation.start()
      if dictation.isRecording {
        state = .pressed(since: pressedAt)
      }
    case .awaitingSecondPress:
      state = .secondPress(since: .now)
    case .latched:
      state = .stopPress
    case .pressed, .secondPress, .stopPress:
      break
    }
  }

  private func handleUp() {
    dropStateIfRecordingEnded()
    switch state {
    case .pressed(let since):
      switch preferences.hotkeyMode {
      case .hold:
        finish()
      case .toggle:
        latch()
      case .holdOrDoublePress:
        if isShortPress(since: since) {
          awaitSecondPress()
        } else {
          finish()
        }
      }
    case .secondPress(let since):
      if isShortPress(since: since) {
        latch()
      } else {
        finish()
      }
    case .stopPress:
      finish()
    case .idle, .awaitingSecondPress, .latched:
      break
    }
  }

  private func handleCancel() {
    dropStateIfRecordingEnded()
    switch state {
    case .pressed, .secondPress:
      state = .idle
      dictation.cancel()
    case .stopPress:
      log.info("[hotkey] chord during latched recording, ignoring")
      state = .latched
    case .idle, .awaitingSecondPress, .latched:
      break
    }
  }

  private func handleSecondPressTimeout() {
    guard case .awaitingSecondPress = state else { return }
    log.info("[hotkey] no second press, cancelling")
    state = .idle
    dictation.cancel()
  }

  // MARK: - State

  private func dropStateIfRecordingEnded() {
    guard state != .idle, !dictation.isRecording else { return }
    log.info("[hotkey] recording ended elsewhere, resetting state")
    state = .idle
  }

  private func isShortPress(since: ContinuousClock.Instant) -> Bool {
    since.duration(to: .now) < Self.shortPressLimit
  }

  private func awaitSecondPress() {
    let timeout = Task { @MainActor [weak self] in
      try? await Task.sleep(for: Self.secondPressWindow)
      guard !Task.isCancelled else { return }
      self?.handleSecondPressTimeout()
    }
    state = .awaitingSecondPress(timeout: timeout)
  }

  private func latch() {
    log.info("[hotkey] recording latched")
    state = .latched
  }

  private func finish() {
    state = .idle
    dictation.stop()
  }

  private func reset() {
    state = .idle
    dictation.cancel()
  }

  // MARK: - Observation

  private func observePreferences() {
    observe { [weak self] in
      _ = self?.preferences.hotkeyPreset
      _ = self?.preferences.hotkeyMode
    } onChange: { [weak self] in
      self?.applyPreset()
      self?.reset()
    }
  }

  /// Bring the tap up the moment accessibility flips to granted — covers the
  /// first-launch flow where the user toggles the permission in System
  /// Settings after the bootstrap retry has already run.
  private func observeAccessibility() {
    observe { [weak self] in
      _ = self?.readiness.accessibility
    } onChange: { [weak self] in
      self?.startTapIfAllowed()
    }
  }

  private func applyPreset() {
    monitor.update(hotkey: preferences.hotkeyPreset.hotkey)
    log.info(
      "[hotkey] rebind preset=\(self.preferences.hotkeyPreset.rawValue, privacy: .public) mode=\(self.preferences.hotkeyMode.rawValue, privacy: .public)"
    )
  }
}
