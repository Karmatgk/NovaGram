import Foundation

/// Severity is a triage hint, not a verdict that a sender or message is malicious.
public enum NovaGramRiskSeverity: Int, Comparable {
    case informational = 0
    case suspicious = 1
    case high = 2

    public static func < (lhs: NovaGramRiskSeverity, rhs: NovaGramRiskSeverity) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }
}

/// A transparent explanation emitted by the local, rule-based message analyzer.
public struct NovaGramMessageRiskFinding: Equatable {
    public let ruleID: String
    public let severity: NovaGramRiskSeverity
    public let title: String
    public let explanation: String
    public let indicators: [String]

    public init(ruleID: String, severity: NovaGramRiskSeverity, title: String, explanation: String, indicators: [String]) {
        self.ruleID = ruleID
        self.severity = severity
        self.title = title
        self.explanation = explanation
        self.indicators = indicators
    }
}

/// Local-only heuristics for messages explicitly supplied by the caller.
///
/// This type does not access Telegram accounts, chats, contacts, network services or files.
/// Callers are responsible for obtaining the message text from a chat the user selected and
/// is authorized to review. Findings are advisory and must never trigger automatic moderation.
public enum NovaGramMessageRiskAnalyzer {
    private struct Rule {
        let id: String
        let severity: NovaGramRiskSeverity
        let title: String
        let explanation: String
        let indicators: [String]
    }

    private static let rules: [Rule] = [
        Rule(
            id: "credential.request",
            severity: .high,
            title: "Possible credential request",
            explanation: "The message appears to ask for a password or login credential. Never send passwords in chat.",
            indicators: ["send your password", "share your password", "enter your password", "password to verify"]
        ),
        Rule(
            id: "telegram.login_code.request",
            severity: .high,
            title: "Possible login-code theft",
            explanation: "The message appears to request a Telegram or account verification code. Login codes should not be shared with anyone.",
            indicators: ["send me the code", "share the code", "verification code", "login code", "код подтверждения", "код входа", "пришли код", "скинь код"]
        ),
        Rule(
            id: "urgent.account.threat",
            severity: .suspicious,
            title: "Urgent account threat",
            explanation: "The message combines account-related language with urgency or a threat. Verify it through the service's official app or website.",
            indicators: ["account will be suspended", "account will be blocked", "аккаунт будет заблокирован", "аккаунт заблокируют", "срочно подтвердите"]
        ),
        Rule(
            id: "prize.payment.bait",
            severity: .suspicious,
            title: "Possible prize or payment bait",
            explanation: "The message uses a prize or reward claim together with a payment request. Check independently before paying or sharing details.",
            indicators: ["claim your prize", "you have won", "pay a fee to receive", "получить приз", "вы выиграли", "оплатите комиссию"]
        )
    ]

    /// Analyze one message string and return deterministic findings ordered by severity.
    public static func analyze(_ message: String) -> [NovaGramMessageRiskFinding] {
        let normalized = normalize(message)
        guard !normalized.isEmpty else {
            return []
        }

        var findings: [NovaGramMessageRiskFinding] = []

        for rule in rules {
            let matched = rule.indicators.filter { normalized.contains(normalize($0)) }
            if !matched.isEmpty {
                findings.append(NovaGramMessageRiskFinding(
                    ruleID: rule.id,
                    severity: rule.severity,
                    title: rule.title,
                    explanation: rule.explanation,
                    indicators: matched
                ))
            }
        }

        findings.append(contentsOf: suspiciousURLFindings(in: message))

        return findings.sorted {
            if $0.severity != $1.severity {
                return $0.severity > $1.severity
            }
            return $0.ruleID < $1.ruleID
        }
    }

    private static func normalize(_ value: String) -> String {
        return value.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
    }

    private static func suspiciousURLFindings(in message: String) -> [NovaGramMessageRiskFinding] {
        let pattern = #"https?://[^\s<>()]+"#
        guard let expression = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return []
        }

        let fullRange = NSRange(message.startIndex..<message.endIndex, in: message)
        let matches = expression.matches(in: message, options: [], range: fullRange)
        var findings: [NovaGramMessageRiskFinding] = []

        for match in matches {
            guard let range = Range(match.range, in: message) else {
                continue
            }
            let urlText = String(message[range]).trimmingCharacters(in: CharacterSet(charactersIn: ".,!?;:"))
            guard let host = URLComponents(string: urlText)?.host?.lowercased(), !host.isEmpty else {
                continue
            }

            if let rawHost = rawURLHost(urlText), rawHost.contains("xn--") {
                findings.append(NovaGramMessageRiskFinding(
                    ruleID: "url.punycode.host",
                    severity: .suspicious,
                    title: "Internationalized URL host",
                    explanation: "The link uses a punycode hostname. Inspect the exact domain carefully before opening it.",
                    indicators: [rawHost]
                ))
            } else if isIPAddress(host) {
                findings.append(NovaGramMessageRiskFinding(
                    ruleID: "url.ip.host",
                    severity: .suspicious,
                    title: "Link uses an IP address",
                    explanation: "The link points directly to an IP address rather than a recognizable domain. Verify its source before opening it.",
                    indicators: [host]
                ))
            } else if host.contains("telegram") && !isOfficialTelegramHost(host) {
                findings.append(NovaGramMessageRiskFinding(
                    ruleID: "url.telegram.impersonation",
                    severity: .high,
                    title: "Possible Telegram impersonation domain",
                    explanation: "The hostname contains the word Telegram but is not an official Telegram domain. Do not enter credentials there.",
                    indicators: [host]
                ))
            }
        }

        return findings
    }

    /// URLComponents.host may decode IDNA labels to Unicode. Inspect the original authority
    /// as well so a punycode hostname is not missed after normalization.
    private static func rawURLHost(_ urlText: String) -> String? {
        guard let authority = urlText.components(separatedBy: "://").dropFirst().first?
            .components(separatedBy: CharacterSet(charactersIn: "/?#")).first else {
            return nil
        }
        let withoutUserInfo = authority.split(separator: "@", omittingEmptySubsequences: false).last.map(String.init) ?? authority
        let host: String
        if withoutUserInfo.hasPrefix("["),
           let closingBracket = withoutUserInfo.firstIndex(of: "]") {
            host = String(withoutUserInfo[...closingBracket])
        } else {
            host = withoutUserInfo.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? withoutUserInfo
        }
        return host.lowercased()
    }

    private static func isIPAddress(_ host: String) -> Bool {
        let octets = host.split(separator: ".", omittingEmptySubsequences: false)
        guard octets.count == 4 else {
            return false
        }
        return octets.allSatisfy { octet in
            guard !octet.isEmpty, octet.allSatisfy(\.isNumber), let value = Int(octet) else {
                return false
            }
            return (0...255).contains(value)
        }
    }

    private static func isOfficialTelegramHost(_ host: String) -> Bool {
        let official = ["telegram.org", "telegram.me", "t.me"]
        return official.contains(where: { host == $0 || host.hasSuffix("." + $0) })
    }
}
