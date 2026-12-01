import UIKit

/// An opt-in local security check. The user pastes text explicitly; nothing is read from Telegram.
public final class NovaGramSecurityCenterViewController: UIViewController, UITextViewDelegate {
    private let messageInput = UITextView()
    private let analyzeButton = UIButton(type: .system)
    private let resultsStack = UIStackView()
    private let privacyNote = UILabel()

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Центр безопасности"
        self.view.backgroundColor = .systemGroupedBackground
        self.navigationItem.largeTitleDisplayMode = .never
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .close, target: self, action: #selector(self.closePressed))
        self.buildLayout()
    }

    @objc private func closePressed() {
        self.dismiss(animated: true)
    }

    private func buildLayout() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false

        let heading = UILabel()
        heading.text = "Проверка сообщения"
        heading.font = .preferredFont(forTextStyle: .title2)
        heading.textColor = .label

        let description = UILabel()
        description.text = "Вставь текст сообщения или ссылку. Анализ выполняется локально по набору понятных правил."
        description.font = .preferredFont(forTextStyle: .subheadline)
        description.textColor = .secondaryLabel
        description.numberOfLines = 0

        self.messageInput.font = .preferredFont(forTextStyle: .body)
        self.messageInput.backgroundColor = .secondarySystemGroupedBackground
        self.messageInput.layer.cornerRadius = 12
        self.messageInput.layer.borderWidth = 1 / max(self.traitCollection.displayScale, 1)
        self.messageInput.layer.borderColor = UIColor.separator.cgColor
        self.messageInput.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        self.messageInput.accessibilityLabel = "Текст для проверки"
        self.messageInput.delegate = self
        self.messageInput.heightAnchor.constraint(greaterThanOrEqualToConstant: 150).isActive = true

        self.analyzeButton.setTitle("Проверить текст", for: .normal)
        self.analyzeButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        self.analyzeButton.backgroundColor = .systemBlue
        self.analyzeButton.tintColor = .white
        self.analyzeButton.layer.cornerRadius = 12
        self.analyzeButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
        self.analyzeButton.addTarget(self, action: #selector(self.analyzePressed), for: .touchUpInside)

        self.privacyNote.text = "Приватность: текст анализируется на устройстве. Он не отправляется на сервер и не извлекается из чатов автоматически."
        self.privacyNote.font = .preferredFont(forTextStyle: .footnote)
        self.privacyNote.textColor = .secondaryLabel
        self.privacyNote.numberOfLines = 0

        self.resultsStack.axis = .vertical
        self.resultsStack.spacing = 10

        stack.addArrangedSubview(heading)
        stack.addArrangedSubview(description)
        stack.addArrangedSubview(self.messageInput)
        stack.addArrangedSubview(self.analyzeButton)
        stack.addArrangedSubview(self.privacyNote)
        stack.addArrangedSubview(self.resultsStack)
        self.view.addSubview(scrollView)
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24)
        ])
    }

    @objc private func analyzePressed() {
        self.messageInput.resignFirstResponder()
        self.resultsStack.arrangedSubviews.forEach { view in
            self.resultsStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        let text = self.messageInput.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            self.addResultCard(title: "Нечего проверять", detail: "Вставь текст сообщения или ссылку.", severity: nil)
            return
        }

        let findings = NovaGramMessageRiskAnalyzer.analyze(text)
        guard !findings.isEmpty else {
            self.addResultCard(title: "Подозрительные признаки не найдены", detail: "Это не гарантия безопасности. Не открывай неизвестные ссылки и не передавай коды входа или пароли.", severity: .informational)
            return
        }

        for finding in findings {
            let indicators = finding.indicators.joined(separator: ", ")
            self.addResultCard(
                title: finding.title,
                detail: finding.explanation + (indicators.isEmpty ? "" : "\nСовпадения: " + indicators),
                severity: finding.severity
            )
        }
    }

    private func addResultCard(title: String, detail: String, severity: NovaGramRiskSeverity?) {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 12
        card.layer.borderWidth = 1 / max(self.traitCollection.displayScale, 1)
        card.layer.borderColor = UIColor.separator.withAlphaComponent(0.35).cgColor

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 0

        let detailLabel = UILabel()
        detailLabel.text = detail
        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 0

        let badge = UILabel()
        switch severity {
        case .high:
            badge.text = "ВЫСОКИЙ РИСК"
            badge.textColor = .systemRed
        case .suspicious:
            badge.text = "ПОДОЗРИТЕЛЬНО"
            badge.textColor = .systemOrange
        case .informational:
            badge.text = "ИНФОРМАЦИЯ"
            badge.textColor = .systemBlue
        case nil:
            badge.text = "ВВОД"
            badge.textColor = .secondaryLabel
        }
        badge.font = .systemFont(ofSize: UIFont.preferredFont(forTextStyle: .caption1).pointSize, weight: .bold)
        badge.numberOfLines = 1

        let content = UIStackView(arrangedSubviews: [badge, titleLabel, detailLabel])
        content.axis = .vertical
        content.spacing = 6
        content.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            content.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            content.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            content.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
        ])
        self.resultsStack.addArrangedSubview(card)
    }
}
