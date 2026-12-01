import UIKit

/// User-initiated public-web username search. Search results stay in the search
/// provider; NovaGram does not scrape pages or infer a person's identity.
public final class NovaGramOSINTViewController: UIViewController, UITextFieldDelegate {
    private let usernameField = UITextField()
    private let resultsStack = UIStackView()
    private let scrollView = UIScrollView()
    private var searchRequests: [ObjectIdentifier: NovaGramOSINTSearchRequest] = [:]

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

        let searchButton = UIButton(type: .system)
        searchButton.setTitle("Сформировать поиск", for: .normal)
        searchButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        searchButton.backgroundColor = .systemBlue
        searchButton.tintColor = .white
        searchButton.layer.cornerRadius = 12
        searchButton.contentEdgeInsets = UIEdgeInsets(top: 13, left: 18, bottom: 13, right: 18)
        searchButton.addTarget(self, action: #selector(self.searchPressed), for: .touchUpInside)

        let privacy = UILabel()
        privacy.text = "Поиск выполняется только по публичному вебу. Совпадение имени пользователя само по себе не подтверждает, что найденные страницы принадлежат одному человеку."
        privacy.font = .preferredFont(forTextStyle: .footnote)
        privacy.textColor = .secondaryLabel
        privacy.numberOfLines = 0

        self.resultsStack.axis = .vertical
        self.resultsStack.spacing = 10

        content.addArrangedSubview(heading)
        content.addArrangedSubview(explanation)
        content.addArrangedSubview(self.usernameField)
        content.addArrangedSubview(searchButton)
        content.addArrangedSubview(privacy)
        content.addArrangedSubview(self.resultsStack)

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

    @objc private func searchPressed() {
        self.usernameField.resignFirstResponder()
        self.resultsStack.arrangedSubviews.forEach {
            self.resultsStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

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
        row.backgroundColor = .secondarySystemGroupedBackground
        row.layer.cornerRadius = 12
        row.isLayoutMarginsRelativeArrangement = true
        row.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14)
        self.resultsStack.addArrangedSubview(row)
    }

    @objc private func openSearchButtonPressed(_ sender: UIButton) {
        guard let request = self.searchRequests[ObjectIdentifier(sender)] else { return }
        UIApplication.shared.open(request.url, options: [:])
    }

    private func addNotice(_ title: String, detail: String) {
        let label = UILabel()
        label.text = title + "\n" + detail
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .systemOrange
        label.numberOfLines = 0
        self.resultsStack.addArrangedSubview(label)
    }

    private func openSearch(query: String, provider: String) {
        var components: URLComponents?
        switch provider {
        case "Google":
            components = URLComponents(string: "https://www.google.com/search")
        case "Bing":
            components = URLComponents(string: "https://www.bing.com/search")
        default:
            components = URLComponents(string: "https://duckduckgo.com/")
        }
        components?.queryItems = [URLQueryItem(name: "q", value: query)]
        guard let url = components?.url else { return }
        UIApplication.shared.open(url, options: [:])
    }

    public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.searchPressed()
        return true
    }
}