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

        print("NovaGram analyzer smoke tests: PASS")
    }
}
