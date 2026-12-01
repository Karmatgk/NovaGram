import UIKit

/// Manual, local-only audit of text explicitly pasted by the user.
/// It never reads Telegram chats, groups or channels on its own.
public final class NovaGramCommunityAuditViewController: UIViewController, UITextViewDelegate {
    private let sourceNameField = UITextField()
    private let sourceTypeControl = UISegmentedControl(items: ["Группа", "Канал"])
    private let messagesInput = UITextView()
    private let resultsStack = UIStackView()
    private let summaryLabel = UILabel()

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Анализ групп и каналов"
        self.view.backgroundColor = .systemGroupedBackground
        self.navigationItem.largeTitleDisplayMode = .never
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(self.closePressed)
        )
        self.buildLayout()
    }

    @objc private func closePressed() {
        self.dismiss(animated: true)
    }

    private func buildLayout() {
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        let intro = UILabel()
        intro.text = "Вставь сообщения, которые ты имеешь право анализировать. Каждый пост отделяй пустой строкой. Проверка выполняется локально."
        intro.font = .preferredFont(forTextStyle: .subheadline)
        intro.textColor = .secondaryLabel
        intro.numberOfLines = 0

        self.sourceNameField.borderStyle = .roundedRect
        self.sourceNameField.placeholder = "Название или ссылка на источник (необязательно)"
        self.sourceNameField.autocapitalizationType = .sentences
        self.sourceNameField.accessibilityLabel = "Название анализируемого источника"

        self.sourceTypeControl.selectedSegmentIndex = 0
        self.sourceTypeControl.accessibilityLabel = "Тип источника"

        self.messagesInput.font = .preferredFont(forTextStyle: .body)
        self.messagesInput.backgroundColor = .secondarySystemGroupedBackground
        self.messagesInput.layer.cornerRadius = 12
        self.messagesInput.layer.borderWidth = 1 / max(self.traitCollection.displayScale, 1)
        self.messagesInput.layer.borderColor = UIColor.separator.cgColor
        self.messagesInput.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        self.messagesInput.heightAnchor.constraint(greaterThanOrEqualToConstant: 220).isActive = true
        self.messagesInput.accessibilityLabel = "Сообщения для локального анализа"

        let analyzeButton = UIButton(type: .system)
        analyzeButton.setTitle("Проверить вставленные сообщения", for: .normal)
        analyzeButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        analyzeButton.backgroundColor = .systemBlue
        analyzeButton.tintColor = .white
        analyzeButton.layer.cornerRadius = 12
        analyzeButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
        analyzeButton.addTarget(self, action: #selector(self.analyzePressed), for: .touchUpInside)

        self.summaryLabel.font = .preferredFont(forTextStyle: .headline)
        self.summaryLabel.textColor = .label
        self.summaryLabel.numberOfLines = 0

        self.resultsStack.axis = .vertical
        self.resultsStack.spacing = 10

        stack.addArrangedSubview(intro)
        stack.addArrangedSubview(self.sourceNameField)
        stack.addArrangedSubview(self.sourceTypeControl)
        stack.addArrangedSubview(self.messagesInput)
        stack.addArrangedSubview(analyzeButton)
        stack.addArrangedSubview(self.summaryLabel)
        stack.addArrangedSubview(self.resultsStack)

        self.view.addSubview(scroll)
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -18),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -24)
        ])
    }

    @objc private func analyzePressed() {
        self.view.endEditing(true)
        self.resultsStack.arrangedSubviews.forEach {
            self.resultsStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        let posts = (self.messagesInput.text ?? "")
            .components(separatedBy: CharacterSet.newlines.union(.init(charactersIn: "\r")))
            .reduce(into: [String]()) { chunks, line in
                if line.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    if !chunks.isEmpty && !chunks[chunks.count - 1].isEmpty {
                        chunks.append("")
                    }
                } else if chunks.isEmpty {
                    chunks.append(line)
                } else {
                    if chunks[chunks.count - 1].isEmpty {
                        chunks.append(line)
                    } else {
                        chunks[chunks.count - 1] += "\n" + line
                    }
                }
            }
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

        guard !posts.isEmpty else {
            self.summaryLabel.text = "Добавь хотя бы один пост или сообщение."
            return
        }

        var flaggedPosts = 0
        var highRiskPosts = 0
        var totalFindings = 0
        for (index, post) in posts.enumerated() {
            let findings = NovaGramMessageRiskAnalyzer.analyze(post)
            guard !findings.isEmpty else { continue }
            flaggedPosts += 1
            totalFindings += findings.count
            if findings.contains(where: { $0.severity == .high }) {
                highRiskPosts += 1
            }
            self.addFindingCard(postNumber: index + 1, findings: findings)
        }

        let sourceType = self.sourceTypeControl.selectedSegmentIndex == 1 ? "канал" : "группа"
        let sourceName = (self.sourceNameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let sourceDescription = sourceName.isEmpty ? sourceType : "\(sourceType): \(sourceName)"
        self.summaryLabel.text = """
        Проверено: \(posts.count) постов
        Источник: \(sourceDescription)
        С признаками риска: \(flaggedPosts)
        С высоким риском: \(highRiskPosts)
        Всего срабатываний правил: \(totalFindings)
        """
        if flaggedPosts == 0 {
            self.addNotice("Совпадений не найдено", detail: "Это не подтверждает безопасность источника. Проверены только вставленные тексты и ограниченный набор эвристик.")
        }
    }

    private func addFindingCard(postNumber: Int, findings: [NovaGramMessageRiskFinding]) {
        let card = UIStackView()
        card.axis = .vertical
        card.spacing = 7
        let heading = UILabel()
        heading.text = "Пост \(postNumber) • \(findings.count) признаков"
        heading.font = .preferredFont(forTextStyle: .headline)
        heading.textColor = .label
        card.addArrangedSubview(heading)

        for finding in findings {
            let item = UILabel()
            item.text = finding.title + "\n" + finding.explanation
            item.font = .preferredFont(forTextStyle: .subheadline)
            item.textColor = finding.severity == .high ? .systemRed : .secondaryLabel
            item.numberOfLines = 0
            card.addArrangedSubview(item)
        }

        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 12
        card.isLayoutMarginsRelativeArrangement = true
        card.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14)
        self.resultsStack.addArrangedSubview(card)
    }

    private func addNotice(_ title: String, detail: String) {
        let label = UILabel()
        label.text = title + "\n" + detail
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        self.resultsStack.addArrangedSubview(label)
    }
}
