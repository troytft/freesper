import Foundation
import OSLog

@Observable
final class DictationHistoryStore {
  static let limit = 50

  private(set) var entries: [DictationHistoryEntry]
  private let fileURL: URL?
  private let log: Logger

  init(log: Logger) {
    self.log = log
    self.fileURL = Self.resolveFileURL(log: log)
    self.entries = fileURL.map { Self.load(from: $0, log: log) } ?? []
  }

  func record(_ text: String) {
    entries.insert(DictationHistoryEntry(id: UUID(), createdAt: .now, text: text), at: 0)
    if entries.count > Self.limit {
      entries.removeLast(entries.count - Self.limit)
    }
    save()
  }

  func clear() {
    entries.removeAll()
    save()
  }

  private func save() {
    guard let fileURL else { return }
    do {
      try FileManager.default.createDirectory(
        at: fileURL.deletingLastPathComponent(),
        withIntermediateDirectories: true
      )
      try JSONEncoder().encode(entries).write(to: fileURL, options: .atomic)
    } catch {
      log.error("[history] save failed: \(error.localizedDescription, privacy: .public)")
    }
  }

  private static func load(from fileURL: URL, log: Logger) -> [DictationHistoryEntry] {
    guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
    do {
      let entries = try JSONDecoder().decode(
        [DictationHistoryEntry].self,
        from: Data(contentsOf: fileURL)
      )
      return Array(entries.prefix(limit))
    } catch {
      log.error("[history] load failed: \(error.localizedDescription, privacy: .public)")
      return []
    }
  }

  private static func resolveFileURL(log: Logger) -> URL? {
    do {
      return try FileManager.default.url(
        for: .applicationSupportDirectory,
        in: .userDomainMask,
        appropriateFor: nil,
        create: true
      )
      .appendingPathComponent("Freesper", isDirectory: true)
      .appendingPathComponent("History.json", isDirectory: false)
    } catch {
      log.error(
        "[history] application support unreachable: \(error.localizedDescription, privacy: .public)"
      )
      return nil
    }
  }
}
