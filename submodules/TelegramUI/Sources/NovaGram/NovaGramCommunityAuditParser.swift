import Foundation

/// Splits explicitly pasted group/channel text into posts separated by blank lines.
public enum NovaGramCommunityAuditParser {
    public static func posts(from text: String) -> [String] {
        var posts: [String] = []
        var currentLines: [String] = []

        for line in text.components(separatedBy: .newlines) {
            if line.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                if !currentLines.isEmpty {
                    let post = currentLines.joined(separator: "\n")
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    if !post.isEmpty {
                        posts.append(post)
                    }
                    currentLines.removeAll(keepingCapacity: true)
                }
            } else {
                currentLines.append(line)
            }
        }

        if !currentLines.isEmpty {
            let post = currentLines.joined(separator: "\n")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !post.isEmpty {
                posts.append(post)
            }
        }
        return posts
    }
}
