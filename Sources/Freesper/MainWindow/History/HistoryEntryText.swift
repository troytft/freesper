import SwiftUI

struct HistoryEntryText: View {
  let text: String

  @State private var isExpanded = false
  @State private var fullHeight: CGFloat = 0
  @State private var collapsedHeight: CGFloat = 0

  private let fadeWidth: CGFloat = 24

  private var isTruncated: Bool {
    fullHeight > collapsedHeight + 0.5
  }

  var body: some View {
    content
      .textSelection(.enabled)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(alignment: .topLeading) {
        measurement
      }
  }

  @ViewBuilder
  private var content: some View {
    if !isTruncated {
      Text(text)
    } else if isExpanded {
      Text(expandedText)
        .environment(
          \.openURL,
          OpenURLAction { _ in
            isExpanded = false
            return .handled
          })
    } else {
      collapsedText
    }
  }

  private var collapsedText: some View {
    Text(text)
      .fixedSize(horizontal: false, vertical: true)
      .frame(maxWidth: .infinity, maxHeight: collapsedHeight, alignment: .topLeading)
      .clipped()
      .mask {
        Rectangle()
          .overlay(alignment: .bottomTrailing) {
            moreLabel
              .hidden()
              .padding(.leading, fadeWidth)
              .background {
                HStack(spacing: 0) {
                  LinearGradient(
                    colors: [.clear, .black],
                    startPoint: .leading,
                    endPoint: .trailing
                  )
                  .frame(width: fadeWidth)
                  Color.black
                }
              }
              .blendMode(.destinationOut)
          }
          .compositingGroup()
      }
      .overlay(alignment: .bottomTrailing) {
        Button {
          isExpanded = true
        } label: {
          moreLabel.foregroundStyle(.tint)
        }
        .buttonStyle(.plain)
      }
  }

  private var moreLabel: some View {
    Text("history.more").bold()
  }

  private var expandedText: AttributedString {
    var less = AttributedString(localized: "history.less")
    less.inlinePresentationIntent = .stronglyEmphasized
    less.link = URL(string: "freesper:collapse")
    return AttributedString(text) + AttributedString(" ") + less
  }

  private var measurement: some View {
    ZStack(alignment: .topLeading) {
      Text(text)
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self, of: \.size.height) { fullHeight = $0 }
      Text(text)
        .lineLimit(2)
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self, of: \.size.height) { collapsedHeight = $0 }
    }
    .hidden()
  }
}
