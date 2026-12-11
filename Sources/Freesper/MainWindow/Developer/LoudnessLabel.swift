#if DEBUG

  import SwiftUI

  struct LoudnessLabel: View {
    let loudness: OverlayPlayground.Loudness

    var text: Text {
      switch loudness {
      case .quiet: Text("developer.overlay.loudness.quiet")
      case .normal: Text("developer.overlay.loudness.normal")
      case .loud: Text("developer.overlay.loudness.loud")
      }
    }

    var body: some View { text }
  }

#endif
