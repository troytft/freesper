import AppKit
import SwiftUI

struct AboutView: View {
  private let repositoryURL = URL(string: "https://github.com/troytft/freesper")!
  private let issuesURL = URL(string: "https://github.com/troytft/freesper/issues/new")!

  var body: some View {
    VStack(spacing: 16) {
      Image(nsImage: NSApplication.shared.applicationIconImage)
        .resizable()
        .frame(width: 96, height: 96)
      VStack(spacing: 4) {
        Text("about.app_name")
          .font(.title.weight(.semibold))
        Text("about.version \(version)")
          .font(.callout.monospacedDigit())
          .foregroundStyle(.secondary)
      }
      HStack(spacing: 16) {
        Link("about.view_on_github", destination: repositoryURL)
        Link("about.report_issue", destination: issuesURL)
      }
      VStack(spacing: 2) {
        Text("about.license")
        Text("about.credits")
      }
      .font(.footnote)
      .foregroundStyle(.secondary)
    }
    .padding(40)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private var version: String {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as! String
  }
}
