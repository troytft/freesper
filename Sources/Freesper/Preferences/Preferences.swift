import Foundation
import Observation

@MainActor
@Observable
final class Preferences {
  private let defaults: UserDefaults

  /// Core Audio device UID of the user's preferred microphone. `nil` means
  /// "follow the system default input".
  var microphoneUID: String? {
    didSet {
      guard oldValue != microphoneUID else { return }
      defaults.set(microphoneUID, forKey: Keys.microphoneUID)
    }
  }

  var hotkeyPreset: HotkeyPreset {
    didSet {
      guard oldValue != hotkeyPreset else { return }
      defaults.set(hotkeyPreset.rawValue, forKey: Keys.hotkeyPreset)
    }
  }

  var hotkeyMode: HotkeyMode {
    didSet {
      guard oldValue != hotkeyMode else { return }
      defaults.set(hotkeyMode.rawValue, forKey: Keys.hotkeyMode)
    }
  }

  var showDockIcon: Bool {
    didSet {
      guard oldValue != showDockIcon else { return }
      defaults.set(showDockIcon, forKey: Keys.showDockIcon)
    }
  }

  var showOverlay: Bool {
    didSet {
      guard oldValue != showOverlay else { return }
      defaults.set(showOverlay, forKey: Keys.showOverlay)
    }
  }

  var hasCompletedOnboarding: Bool {
    didSet {
      guard oldValue != hasCompletedOnboarding else { return }
      defaults.set(hasCompletedOnboarding, forKey: Keys.hasCompletedOnboarding)
    }
  }

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    self.microphoneUID = defaults.string(forKey: Keys.microphoneUID)
    self.hotkeyPreset =
      defaults.string(forKey: Keys.hotkeyPreset)
      .flatMap(HotkeyPreset.init(rawValue:)) ?? .fn
    self.hotkeyMode =
      defaults.string(forKey: Keys.hotkeyMode)
      .flatMap(HotkeyMode.init(rawValue:)) ?? .holdOrDoublePress
    self.showDockIcon =
      (defaults.object(forKey: Keys.showDockIcon) as? Bool) ?? true
    self.showOverlay =
      (defaults.object(forKey: Keys.showOverlay) as? Bool) ?? true
    self.hasCompletedOnboarding =
      (defaults.object(forKey: Keys.hasCompletedOnboarding) as? Bool) ?? false
  }

  private enum Keys {
    static let microphoneUID = "preferences.microphoneUID"
    static let hotkeyPreset = "preferences.hotkeyPreset"
    static let hotkeyMode = "preferences.hotkeyMode"
    static let showDockIcon = "preferences.showDockIcon"
    static let showOverlay = "preferences.showOverlay"
    static let hasCompletedOnboarding = "preferences.hasCompletedOnboarding"
  }
}
