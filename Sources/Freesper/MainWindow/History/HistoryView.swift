import SwiftUI

struct HistoryView: View {
  let history: DictationHistoryStore

  @State private var isConfirmingClear = false

  var body: some View {
    if history.entries.isEmpty {
      ContentUnavailableView {
        Text("history.empty.title")
      }
    } else {
      TimelineView(.everyMinute) { context in
        Form {
          Section {
            ForEach(history.entries) { entry in
              HistoryEntryRow(entry: entry, now: context.date)
            }
          } header: {
            HStack(alignment: .firstTextBaseline) {
              Text("history.footer \(DictationHistoryStore.limit)")
                .font(.body)
                .fontWeight(.regular)
                .foregroundStyle(.secondary)
              Spacer()
              Button("history.clear") { isConfirmingClear = true }
            }
          }
        }
        .formStyle(.grouped)
      }
      .confirmationDialog(
        "history.clear_confirmation.title",
        isPresented: $isConfirmingClear,
        titleVisibility: .visible
      ) {
        Button("history.clear_confirmation.clear", role: .destructive) { history.clear() }
        Button("history.clear_confirmation.cancel", role: .cancel) {}
          .keyboardShortcut(.defaultAction)
      } message: {
        Text("history.clear_confirmation.message")
      }
    }
  }
}
