import Foundation

public struct NovaGramOSINTEvidence: Equatable {
    public enum Confidence: String, CaseIterable {
        case low
        case medium
        case high
    }

    public let title: String
    public let sourceURL: URL
    public let checkedAt: Date
    public let confidence: Confidence
    public let note: String

    public enum ValidationError: Error, Equatable {
        case emptyTitle
        case invalidSourceURL
    }

    public init(
        title: String,
        sourceURL: URL,
        checkedAt: Date = Date(),
        confidence: Confidence = .low,
        note: String = ""
    ) throws {
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty else {
            throw ValidationError.emptyTitle
        }

        guard let scheme = sourceURL.scheme?.lowercased(),
              scheme == "https" || scheme == "http",
              let host = sourceURL.host,
              !host.isEmpty,
              sourceURL.user == nil,
              sourceURL.password == nil else {
            throw ValidationError.invalidSourceURL
        }

        self.title = normalizedTitle
        self.sourceURL = sourceURL
        self.checkedAt = checkedAt
        self.confidence = confidence
        self.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
