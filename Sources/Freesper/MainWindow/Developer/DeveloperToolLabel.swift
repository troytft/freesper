#if DEBUG

  import SwiftUI

  struct DeveloperToolLabel: View {
    let tool: DeveloperView.Tool

    var text: Text {
      switch tool {
      case .overlay: Text("developer.tool.overlay")
      case .diagnostics: Text("developer.tool.diagnostics")
      }
    }

    var body: some View { text }
  }

#endif
