import Foundation

struct DictationHistoryEntry: Codable, Identifiable {
  let id: UUID
  let createdAt: Date
  let text: String
}
