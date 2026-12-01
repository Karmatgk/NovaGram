import UIKit

/// User-initiated public-web username search and session-only evidence notes.
/// NovaGram does not scrape provider pages or infer a person's identity.
public final class NovaGramOSINTViewController: UIViewController, UITextFieldDelegate {
    private let usernameField = UITextField()
    private let resultsStack = UIStackView()
    private let evidenceStack = UIStackView()
    private let scrollView = UIScrollView()
    private let evidenceTitleField = UITextField()
    private let evidenceURLField = UITextField()
    private let evidenceNoteField = UITextField()
    private let confidenceControl = UISegmentedControl(items: ["Низкая", "Средняя", "Высокая"])
    private var searchRequests: [ObjectIdentifier: NovaGramOSINTSearchRequest] = [:]
    private var evidenceRecords: [NovaGramOSINTEvidence] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "NovaOSINT"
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
        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 14
        content.translatesAutoresizingMaskIntoConstraints = false
        self.scrollView.translatesAutoresizingMaskIntoConstraints = false

        let heading = UILabel()
        heading.text = "Поиск публичных упоминаний"
        heading.font = .preferredFont(forTextStyle: .title2)
        heading.textColor = .label

        let explanation = UILabel()
        explanation.text = "Введи username без @. NovaOSINT сформирует поисковые запросы для открытого веба. Результаты открываются у поискового провайдера; NovaGram не обходит авторизацию и не собирает закрытые данные."
        explanation.font = .preferredFont(forTextStyle: .subheadline)
        explanation.textColor = .secondaryLabel
        explanation.numberOfLines = 0

        self.usernameField.borderStyle = .roundedRect
        self.usernameField.backgroundColor = .secondarySystemGroupedBackground
        self.usernameField.placeholder = "например, example_user"
        self.usernameField.autocapitalizationType = .none
        self.usernameField.autocorrectionType = .no
        self.usernameField.spellCheckingType = .no
        self.usernameField.returnKeyType = .search
        self.usernameField.clearButtonMode = .whileEditing
        self.usernameField.accessibilityLabel = "Публичный username для поиска"
        self.usernameField.delegate = self

        let searchButton = self.makeButton(title: "Сформировать поиск", color: .systemBlue, selector: #selector(self.searchPressed))

        let privacy = UILabel()
        privacy.text = "Поиск выполняется только по публичному вебу. Совпадение имени пользователя само по себе не подтверждает, что найденные страницы принадлежат одному человеку."
        privacy.font = .preferredFont(forTextStyle: .footnote)
        privacy.textColor = .secondaryLabel
        privacy.numberOfLines = 0

        self.resultsStack.axis = .vertical
        self.resultsStack.spacing = 10
        self.evidenceStack.axis = .vertical
        self.evidenceStack.spacing = 10

        content.addArrangedSubview(heading)
        content.addArrangedSubview(explanation)
        content.addArrangedSubview(self.usernameField)
        content.addArrangedSubview(searchButton)
        content.addArrangedSubview(privacy)
        content.addArrangedSubview(self.resultsStack)
        content.addArrangedSubview(self.makeSectionHeading("Зафиксировать публичный источник"))
        content.addArrangedSubview(self.makeInfoLabel("Добавляй только открытые страницы, которые проверил самостоятельно. Уровень уверенности — твоя оценка, не автоматический скоринг. Записи хранятся в памяти до закрытия этого экрана и не синхронизируются."))
        
        self.configureEvidenceFields()
        content.addArrangedSubview(self.evidenceTitleField)
        content.addArrangedSubview(self.evidenceURLField)
        content.addArrangedSubview(self.evidenceNoteField)
        content.addArrangedSubview(self.confidenceControl)
        content.addArrangedSubview(self.makeButton(title: "Сохранить находку в сессии", color: .systemGreen, selector: #selector(self.addEvidencePressed)))
        content.addArrangedSubview(self.makeSectionHeading("Зафиксированные источники"))
        content.addArrangedSubview(self.evidenceStack)
        content.addArrangedSubview(self.makeButton(title: "Очистить находки этой сессии", color: .systemRed, selector: #selector(self.clearEvidencePressed)))

        self.view.addSubview(self.scrollView)
        self.scrollView.addSubview(content)
        NSLayoutConstraint.activate([
            self.scrollView.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor),
            self.scrollView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            self.scrollView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            self.scrollView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            content.topAnchor.constraint(equalTo: self.scrollView.contentLayoutGuide.topAnchor, constant: 20),
            content.leadingAnchor.constraint(equalTo: self.scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
            content.trailingAnchor.constraint(equalTo: self.scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
            content.bottomAnchor.constraint(equalTo: self.scrollView.contentLayoutGuide.bottomAnchor, constant: -24)
        ])
    }

    private func configureEvidenceFields() {
        self.evidenceTitleField.borderStyle = .roundedRect
        self.evidenceTitleField.placeholder = "Название или описание результата"
        self.evidenceTitleField.accessibilityLabel = "Название источника"

        self.evidenceURLField.borderStyle = .roundedRect
        self.evidenceURLField.placeholder = "https://example.org/public-page"
        self.evidenceURLField.keyboardType = .URL
        self.evidenceURLField.autocapitalizationType = .none
        self.evidenceURLField.autocorrectionType = .no
        self.evidenceURLField.accessibilityLabel = "Публичная ссылка на источник"

        self.evidenceNoteField.borderStyle = .roundedRect
        self.evidenceNoteField.placeholder = "Заметка: что именно подтверждает источник"
        self.evidenceNoteField.accessibilityLabel = "Заметка аналитика"

        self.confidenceControl.selectedSegmentIndex = 0
        self.confidenceControl.accessibilityLabel = "Уровень уверенности"
    }

    private func makeButton(title: String, color: UIColor, selector: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        button.backgroundColor = color
        button.tintColor = .white
        button.layer.cornerRadius = 12
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
        button.addTarget(self, action: selector, for: .touchUpInside)
        return button
    }

    private func makeSectionHeading(_ title: String) -> UILabel {
        let label = UILabel()
        label.text = title
        label.font = .preferredFont(forTextStyle: .headline)
        label.textColor = .label
        return label
    }

    private func makeInfoLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .footnote)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }

    @objc private func searchPressed() {
        self.usernameField.resignFirstResponder()
        self.resultsStack.arrangedSubviews.forEach {
            self.resultsStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        self.searchRequests.removeAll()

        do {
            let requests = try NovaGramOSINTQueryBuilder.requests(for: self.usernameField.text ?? "")
            for request in requests {
                self.addSearchRow(request: request)
            }
        } catch {
            self.addNotice("Проверь username", detail: "Допускаются 1–64 символа: латинские буквы, цифры и подчёркивание. Введи имя без пробелов.")
        }
    }

    private func addSearchRow(request: NovaGramOSINTSearchRequest) {
        let row = UIStackView()
        row.axis = .vertical
        row.spacing = 5
        row.alignment = .fill

        let label = UILabel()
        label.text = request.title + " • " + request.provider.displayName
        label.font = .preferredFont(forTextStyle: .headline)
        label.textColor = .label

        let button = UIButton(type: .system)
        button.contentHorizontalAlignment = .leading
        button.setTitle("Открыть поисковый запрос ↗", for: .normal)
        self.searchRequests[ObjectIdentifier(button)] = request
        button.addTarget(self, action: #selector(self.openSearchButtonPressed(_:)), for: .touchUpInside)

        row.addArrangedSubview(label)
        row.addArrangedSubview(button)
        self.styleCard(row)
        self.resultsStack.addArrangedSubview(row)
    }

    @objc private func openSearchButtonPressed(_ sender: UIButton) {
        guard let request = self.searchRequests[ObjectIdentifier(sender)] else { return }
        UIApplication.shared.open(request.url, options: [:])
    }

    @objc private func addEvidencePressed() {
        self.view.endEditing(true)
        guard let rawURL = self.evidenceURLField.text,
              let url = URL(string: rawURL.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            self.showInputError("Введи корректную публичную ссылку.")
            return
        }

        let confidence: NovaGramOSINTEvidence.Confidence
        switch self.confidenceControl.selectedSegmentIndex {
        case 1: confidence = .medium
        case 2: confidence = .high
        default: confidence = .low
        }

        do {
            let evidence = try NovaGramOSINTEvidence(
                title: self.evidenceTitleField.text ?? "",
                sourceURL: url,
                confidence: confidence,
                note: self.evidenceNoteField.text ?? ""
            )
            self.evidenceRecords.append(evidence)
            self.renderEvidence()
            self.evidenceTitleField.text = ""
            self.evidenceURLField.text = ""
            self.evidenceNoteField.text = ""
            self.confidenceControl.selectedSegmentIndex = 0
        } catch NovaGramOSINTEvidence.ValidationError.emptyTitle {
            self.showInputError("Добавь название или краткое описание находки.")
        } catch {
            self.showInputError("Разрешены только публичные HTTP/HTTPS-ссылки без логина и пароля в URL.")
        }
    }

    @objc private func clearEvidencePressed() {
        guard !self.evidenceRecords.isEmpty else { return }
        let alert = UIAlertController(
            title: "Очистить находки?",
            message: "Все записи этой сессии будут удалены из памяти экрана.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Очистить", style: .destructive) { [weak self] _ in
            self?.evidenceRecords.removeAll()
            self?.renderEvidence()
        })
        self.present(alert, animated: true)
    }

    private func renderEvidence() {
        self.evidenceStack.arrangedSubviews.forEach {
            self.evidenceStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        guard !self.evidenceRecords.isEmpty else {
            self.evidenceStack.addArrangedSubview(self.makeInfoLabel("Пока нет сохранённых находок."))
            return
        }

        for (index, evidence) in self.evidenceRecords.enumerated() {
            let card = UIStackView()
            card.axis = .vertical
            card.spacing = 6

            let title = UILabel()
            title.text = evidence.title
            title.font = .preferredFont(forTextStyle: .headline)
            title.textColor = .label
            title.numberOfLines = 0

            let confidenceText: String
            switch evidence.confidence {
            case .low: confidenceText = "Низкая"
            case .medium: confidenceText = "Средняя"
            case .high: confidenceText = "Высокая"
            }
            let metadata = self.makeInfoLabel("Уверенность: \(confidenceText) • Проверено: \(DateFormatter.localizedString(from: evidence.checkedAt, dateStyle: .medium, timeStyle: .short))")

            let link = UIButton(type: .system)
            link.contentHorizontalAlignment = .leading
            link.setTitle(evidence.sourceURL.absoluteString, for: .normal)
            link.titleLabel?.numberOfLines = 2
            link.titleLabel?.lineBreakMode = .byTruncatingMiddle
            link.tag = index
            link.addTarget(self, action: #selector(self.openEvidenceLink(_:)), for: .touchUpInside)

            card.addArrangedSubview(title)
            card.addArrangedSubview(metadata)
            card.addArrangedSubview(link)
            if !evidence.note.isEmpty {
                card.addArrangedSubview(self.makeInfoLabel(evidence.note))
            }
            self.styleCard(card)
            self.evidenceStack.addArrangedSubview(card)
        }
    }

    @objc private func openEvidenceLink(_ sender: UIButton) {
        guard self.evidenceRecords.indices.contains(sender.tag) else { return }
        UIApplication.shared.open(self.evidenceRecords[sender.tag].sourceURL, options: [:])
    }

    private func styleCard(_ view: UIView) {
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 12
        if let stack = view as? UIStackView {
            stack.isLayoutMarginsRelativeArrangement = true
        }
        view.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14)
    }

    private func showInputError(_ message: String) {
        let alert = UIAlertController(title: "Не удалось сохранить", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ОК", style: .default))
        self.present(alert, animated: true)
    }

    private func addNotice(_ title: String, detail: String) {
        let label = UILabel()
        label.text = title + "\n" + detail
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .systemOrange
        label.numberOfLines = 0
        self.resultsStack.addArrangedSubview(label)
    }

    public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.searchPressed()
        return true
    }
}
