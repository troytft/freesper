import AppKit
import OSLog

@MainActor
final class DictationCoordinator {
  private enum Phase {
    case idle
    case recording
    case transcribing
  }

  private let log: Logger
  private let readiness: AppReadiness
  private let audio: AudioCaptureService
  private let overlay: OverlayController
  private let transcription: TranscriptionService
  private let lastTranscriptStore: LastTranscriptStore
  private var phase: Phase = .idle
  private var transcribeTask: Task<Void, Never>?

  var isRecording: Bool { phase == .recording }

  init(
    readiness: AppReadiness,
    audio: AudioCaptureService,
    overlay: OverlayController,
    transcription: TranscriptionService,
    lastTranscriptStore: LastTranscriptStore,
    log: Logger
  ) {
    self.readiness = readiness
    self.audio = audio
    self.overlay = overlay
    self.transcription = transcription
    self.lastTranscriptStore = lastTranscriptStore
    self.log = log
    observeReadiness()
  }

  func start() {
    guard phase == .idle else {
      log.info(
        "[dictation] busy phase=\(String(describing: self.phase), privacy: .public), ignoring start"
      )
      return
    }
    guard readiness.mic == .granted else {
      log.info("[dictation] mic not granted, ignoring start")
      NSSound.beep()
      return
    }
    guard readiness.model.isReady else {
      log.info("[dictation] model not ready, ignoring start")
      return
    }
    guard audio.start() else {
      audio.stop()
      log.info("[dictation] audio capture failed to start, ignoring start")
      NSSound.beep()
      return
    }
    log.info("[dictation] start")
    phase = .recording
    audio.beginRecording()
    overlay.setListening()
  }

  func stop() {
    guard phase == .recording else {
      log.info("[dictation] not recording, ignoring stop")
      return
    }
    log.info("[dictation] stop")

    audio.stop()
    let recording = audio.endRecording()
    log.info(
      "[audio] captured samples=\(recording.samples.count, privacy: .public) duration=\(recording.durationSeconds, format: .fixed(precision: 2), privacy: .public)s rmsWindows=\(recording.rmsLevels.count, privacy: .public)"
    )

    phase = .transcribing
    overlay.setTranscribing()
    let samples = recording.samples
    transcribeTask = Task { @MainActor [weak self] in
      guard let self else { return }
      await self.transcribeAndDeliver(samples: samples)
      // If readiness was lost mid-flight, the abort path already reset
      // phase/overlay. Don't clobber whatever state took over.
      guard !Task.isCancelled else { return }
      self.phase = .idle
      self.overlay.setIdle()
      self.transcribeTask = nil
    }
  }

  func cancel() {
    guard phase == .recording else { return }
    log.info("[dictation] cancel")
    teardownRecording()
  }

  private func teardownRecording() {
    audio.stop()
    _ = audio.endRecording()
    phase = .idle
    overlay.setIdle()
  }

  private func transcribeAndDeliver(samples: [Float]) async {
    do {
      let text = try await transcription.transcribe(samples: samples)
      guard !Task.isCancelled else { return }
      let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
      guard !trimmed.isEmpty else {
        log.info("[transcribe] empty result, skipping paste")
        return
      }
      log.info("[transcribe] text=\(trimmed, privacy: .public)")
      lastTranscriptStore.record(trimmed)
      await PasteService.paste(trimmed + " ", log: log)
    } catch {
      log.error("[transcribe] failed: \(error.localizedDescription, privacy: .public)")
    }
  }

  /// Abort any in-flight session if readiness drops.
  private func observeReadiness() {
    observe { [weak self] in
      _ = self?.readiness.isReady
    } onChange: { [weak self] in
      guard let self, !self.readiness.isReady else { return }
      self.abortActiveSession()
    }
  }

  /// Permission revoked or model lost mid-session: tear down silently. The
  /// setup window will be opened by the menu-bar observer, so no alert here.
  private func abortActiveSession() {
    guard phase != .idle else { return }
    log.info(
      "[dictation] readiness lost during \(String(describing: self.phase), privacy: .public), aborting"
    )
    transcribeTask?.cancel()
    transcribeTask = nil
    if phase == .recording {
      teardownRecording()
    } else {
      phase = .idle
      overlay.setIdle()
    }
  }
}
