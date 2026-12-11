import SwiftUI

struct MainSectionLabel: View {
  let section: MainSection

  var text: Text {
    switch section {
    case .settings: Text("main_window.section.settings")
    case .about: Text("main_window.section.about")
    #if DEBUG
      case .developer: Text("main_window.section.developer")
    #endif
    }
  }

  var body: some View { text }
}
