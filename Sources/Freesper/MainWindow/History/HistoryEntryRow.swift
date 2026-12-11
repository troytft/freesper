import SwiftUI

struct HistoryEntryRow: View {
  let entry: DictationHistoryEntry
  let now: Date

  @State private var isCopied = false

  var body: some View {
    HStack(alignment: .top, spacing: 12) {
      VStack(alignment: .leading, spacing: 4) {
        HistoryEntryText(text: entry.text)
        Text(relativeTime)
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      .frame(maxWidth: .infinity, alignment: .leading)

      Button {
        PasteService.copyOnly(entry.text)
        isCopied = true
      } label: {
        ZStack {
          Image(systemName: "doc.on.doc")
            .foregroundStyle(.secondary)
            .opacity(isCopied ? 0 : 1)
          Image(systemName: "checkmark")
            .foregroundStyle(.green)
            .opacity(isCopied ? 1 : 0)
        }
      }
      .buttonStyle(.borderless)
      .help("history.copy")
    }
    .task(id: isCopied) {
      guard isCopied else { return }
      try? await Task.sleep(for: .seconds(1.5))
      isCopied = false
    }
  }

  private var relativeTime: String {
    let formatter = RelativeDateTimeFormatter()
    formatter.dateTimeStyle = .named
    formatter.unitsStyle = .abbreviated
    return formatter.localizedString(
      for: entry.createdAt,
      relativeTo: now.timeIntervalSince(entry.createdAt) < 60 ? entry.createdAt : now
    )
  }
}
