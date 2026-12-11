#if DEBUG

  import SwiftUI

  struct OverlayPhaseLabel: View {
    let phase: OverlayState.Phase

    var text: Text {
      switch phase {
      case .idle: Text("developer.overlay.phase.idle")
      case .hint: Text("developer.overlay.phase.hint")
      case .listening: Text("developer.overlay.phase.listening")
      case .transcribing: Text("developer.overlay.phase.transcribing")
      case .preparing: Text("developer.overlay.phase.preparing")
      }
    }

    var body: some View { text }
  }

#endif
