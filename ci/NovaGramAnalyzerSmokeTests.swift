import Foundation

@main
struct NovaGramAnalyzerSmokeTests {
    static func main() {
        let codeRequest = NovaGramMessageRiskAnalyzer.analyze(
            "Your Telegram account will be suspended. Send me the code now."
        )
        precondition(codeRequest.contains(where: { $0.ruleID == "telegram.login_code.request" }))
        precondition(codeRequest.contains(where: { $0.ruleID == "urgent.account.threat" }))

        let impersonation = NovaGramMessageRiskAnalyzer.analyze(
            "Verify your account at https://telegram-login.example.test/verify"
        )
        precondition(impersonation.contains(where: { $0.ruleID == "url.telegram.impersonation" }))

        let ipLink = NovaGramMessageRiskAnalyzer.analyze(
            "Read the document: https://192.0.2.10/document"
        )
        precondition(ipLink.contains(where: { $0.ruleID == "url.ip.host" }))

        let benign = NovaGramMessageRiskAnalyzer.analyze(
            "Meeting tomorrow at 10:00. Please bring the notes."
        )
        precondition(benign.isEmpty)

        print("NovaGram analyzer smoke tests: PASS")
    }
}
