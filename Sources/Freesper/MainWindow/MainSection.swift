enum MainSection: Hashable, CaseIterable, Identifiable {
  case history
  case settings
  case about
  #if DEBUG
    case developer
  #endif

  var id: Self { self }

  var systemImage: String {
    switch self {
    case .history: "clock"
    case .settings: "gearshape"
    case .about: "info.circle"
    #if DEBUG
      case .developer: "hammer"
    #endif
    }
  }
}
