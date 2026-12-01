import Foundation

public enum NovaGramOSINTProvider: String, CaseIterable {
    case duckDuckGo
    case google
    case bing

    fileprivate var endpoint: String {
        switch self {
        case .duckDuckGo: return "https://duckduckgo.com/"
        case .google: return "https://www.google.com/search"
        case .bing: return "https://www.bing.com/search"
        }
    }

    fileprivate var displayName: String {
        switch self {
        case .duckDuckGo: return "DuckDuckGo"
        case .google: return "Google"
        case .bing: return "Bing"
        }
    }
}

public struct NovaGramOSINTSearchRequest: Equatable {
    public let title: String
    public let provider: NovaGramOSINTProvider
    public let query: String
    public let url: URL
}

/// Builds explicit, user-triggered public-web searches. It does not fetch or scrape results.
public enum NovaGramOSINTQueryBuilder {
    public enum BuildError: Error, Equatable {
        case invalidUsername
    }

    public static func requests(for rawUsername: String) throws -> [NovaGramOSINTSearchRequest] {
        let trimmed = rawUsername.trimmingCharacters(in: .whitespacesAndNewlines)
        let username = trimmed.hasPrefix("@") ? String(trimmed.dropFirst()) : trimmed
        guard isValidUsername(username) else {
            throw BuildError.invalidUsername
        }

        let exact = "\"\\(username)\""
        let atMention = "\"@\\(username)\""
        return [
            makeRequest(title: "Точное совпадение", provider: .duckDuckGo, query: exact),
            makeRequest(title: "Упоминание с @", provider: .duckDuckGo, query: atMention),
            makeRequest(title: "Google", provider: .google, query: exact),
            makeRequest(title: "Bing", provider: .bing, query: exact)
        ]
    }

    public static func isValidUsername(_ value: String) -> Bool {
        guard !value.isEmpty, value.count <= 64 else { return false }
        return value.unicodeScalars.allSatisfy {
            (65...90).contains(Int($0.value)) ||
            (97...122).contains(Int($0.value)) ||
            (48...57).contains(Int($0.value)) ||
            $0.value == 95
        }
    }

    private static func makeRequest(title: String, provider: NovaGramOSINTProvider, query: String) -> NovaGramOSINTSearchRequest {
        var components = URLComponents(string: provider.endpoint)!
        components.queryItems = [URLQueryItem(name: "q", value: query)]
        return NovaGramOSINTSearchRequest(
            title: title,
            provider: provider,
            query: query,
            url: components.url!
        )
    }
}