import SwiftUI

struct ModelErrorLabel: View {
  let error: Error

  var text: Text {
    switch error {
    case ModelError.applicationSupportUnavailable:
      Text("model.error.application_support_unavailable")
    case ModelError.downloadFailed(let message):
      Text(verbatim: message)
    default:
      Text(verbatim: error.localizedDescription)
    }
  }

  var body: some View { text }
}
