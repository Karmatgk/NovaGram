import Foundation

@main
struct NovaGramAnalyzerSmokeTests {
    static func main() {
        let empty = NovaGramMessageRiskAnalyzer.analyze("  \n")
        precondition(empty.isEmpty, "Empty input must not produce findings")

        let codeRequest = NovaGramMessageRiskAnalyzer.analyze(
            "Your Telegram account will be suspended. Send me the code now."
        )
        precondition(codeRequest.contains(where: { $0.ruleID == "telegram.login_code.request" }))
        precondition(codeRequest.contains(where: { $0.ruleID == "urgent.account.threat" }))
        precondition(codeRequest.first?.severity == .high, "Higher severity findings must be listed first")

        let russianCodeRequest = NovaGramMessageRiskAnalyzer.analyze("Пришли код подтверждения")
        precondition(russianCodeRequest.contains(where: { $0.ruleID == "telegram.login_code.request" }))

        let impersonation = NovaGramMessageRiskAnalyzer.analyze(
            "Verify your account at https://telegram-login.example.test/verify"
        )
        precondition(impersonation.contains(where: { $0.ruleID == "url.telegram.impersonation" }))

        let officialTelegram = NovaGramMessageRiskAnalyzer.analyze(
            "Open https://telegram.org/help or https://subdomain.t.me/example"
        )
        precondition(!officialTelegram.contains(where: { $0.ruleID == "url.telegram.impersonation" }))

        let ipLink = NovaGramMessageRiskAnalyzer.analyze(
            "Read the document: https://192.0.2.10/document"
        )
        precondition(ipLink.contains(where: { $0.ruleID == "url.ip.host" }))

        let invalidIP = NovaGramMessageRiskAnalyzer.analyze(
            "This is not a valid IPv4 host: https://999.999.999.999/document"
        )
        precondition(!invalidIP.contains(where: { $0.ruleID == "url.ip.host" }))

        let punycode = NovaGramMessageRiskAnalyzer.analyze(
            "Inspect https://xn--e1afmkfd.example.test carefully"
        )
        precondition(punycode.contains(where: { $0.ruleID == "url.punycode.host" }))

        let prizeBait = NovaGramMessageRiskAnalyzer.analyze(
            "Вы выиграли приз, оплатите комиссию"
        )
        precondition(prizeBait.contains(where: { $0.ruleID == "prize.payment.bait" }))

        let benign = NovaGramMessageRiskAnalyzer.analyze(
            "Meeting tomorrow at 10:00. Please bring the notes."
        )
        precondition(benign.isEmpty, "Ordinary text must not produce findings")

        let osintRequests = try! NovaGramOSINTQueryBuilder.requests(for: " @sample_user ")
        precondition(osintRequests.count == 4, "OSINT should offer two exact DuckDuckGo variants plus Google and Bing")
        precondition(osintRequests[0].query == "\"sample_user\"", "Exact username query must be quoted")
        precondition(osintRequests[1].query == "\"@sample_user\"", "At-mention query must be quoted")
        precondition(osintRequests[2].provider == .google)
        precondition(osintRequests[3].provider == .bing)
        precondition(osintRequests.allSatisfy { $0.url.scheme == "https" }, "OSINT search links must use HTTPS")

        do {
            _ = try NovaGramOSINTQueryBuilder.requests(for: "bad name")
            preconditionFailure("Whitespace must be rejected in usernames")
        } catch NovaGramOSINTQueryBuilder.BuildError.invalidUsername {
            // Expected validation result.
        } catch {
            preconditionFailure("Unexpected OSINT validation error: \\(error)")
        }

        let evidence = try! NovaGramOSINTEvidence(
            title: "Public profile result",
            sourceURL: URL(string: "https://example.test/profile/sample_user")!,
            checkedAt: Date(timeIntervalSince1970: 1_700_000_000),
            confidence: .medium,
            note: "Username match only; identity not verified."
        )
        precondition(evidence.title == "Public profile result")
        precondition(evidence.confidence == .medium)
        precondition(evidence.checkedAt == Date(timeIntervalSince1970: 1_700_000_000))
        precondition(evidence.note.contains("identity not verified"))

        do {
            _ = try NovaGramOSINTEvidence(title: " ", sourceURL: URL(string: "https://example.test")!)
            preconditionFailure("Empty evidence title must be rejected")
        } catch NovaGramOSINTEvidence.ValidationError.emptyTitle {
            // Expected validation result.
        } catch {
            preconditionFailure("Unexpected evidence validation error: \\(error)")
        }

        do {
            _ = try NovaGramOSINTEvidence(title: "Unsafe URL", sourceURL: URL(string: "javascript:alert(1)")!)
            preconditionFailure("Non-web evidence URL must be rejected")
        } catch NovaGramOSINTEvidence.ValidationError.invalidSourceURL {
            // Expected validation result.
        } catch {
            preconditionFailure("Unexpected evidence URL error: \\(error)")
        }

        do {
            _ = try NovaGramOSINTEvidence(title: "Credential URL", sourceURL: URL(string: "https://user:password@example.test/private")!)
            preconditionFailure("Embedded URL credentials must be rejected")
        } catch NovaGramOSINTEvidence.ValidationError.invalidSourceURL {
            // Expected validation result.
        } catch {
            preconditionFailure("Unexpected credential URL error: \\(error)")
        }

        let parsedPosts = NovaGramCommunityAuditParser.posts(
            from: "First line\\ncontinued text\\n\\nSecond post\\n\\n\\nThird post"
        )
        precondition(parsedPosts.count == 3, "Blank lines must delimit community posts")
        precondition(parsedPosts[0] == "First line\\ncontinued text", "Line breaks inside one post must be preserved")
        precondition(parsedPosts[1] == "Second post")
        precondition(parsedPosts[2] == "Third post")
        precondition(NovaGramCommunityAuditParser.posts(from: " \\n\\n  ").isEmpty, "Empty input must produce no posts")

        print("NovaGram analyzer and OSINT query smoke tests: PASS")
    }
}
