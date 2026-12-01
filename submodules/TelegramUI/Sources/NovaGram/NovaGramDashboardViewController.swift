import UIKit

/// First NovaGram dashboard prototype.
///
/// This screen is intentionally self-contained and does not read Telegram data.
/// Security Center, NovaOSINT, manual community audit and Privacy are interactive; statistics remain a placeholder.
/// No Telegram data is read unless a future module explicitly adds a user-controlled source.
public final class NovaGramDashboardViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.055, green: 0.067, blue: 0.09, alpha: 1.0)
                : UIColor(red: 0.96, green: 0.97, blue: 0.99, alpha: 1.0)
        }
        self.title = "NovaGram"
        self.navigationItem.largeTitleDisplayMode = .always
        self.buildLayout()
    }

    private func buildLayout() {
        self.scrollView.translatesAutoresizingMaskIntoConstraints = false
        self.contentStack.translatesAutoresizingMaskIntoConstraints = false
        self.contentStack.axis = .vertical
        self.contentStack.spacing = 18

        self.view.addSubview(self.scrollView)
        self.scrollView.addSubview(self.contentStack)

        NSLayoutConstraint.activate([
            self.scrollView.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor),
            self.scrollView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            self.scrollView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            self.scrollView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            self.contentStack.topAnchor.constraint(equalTo: self.scrollView.contentLayoutGuide.topAnchor, constant: 20),
            self.contentStack.leadingAnchor.constraint(equalTo: self.scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
            self.contentStack.trailingAnchor.constraint(equalTo: self.scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
            self.contentStack.bottomAnchor.constraint(equalTo: self.scrollView.contentLayoutGuide.bottomAnchor, constant: -28)
        ])

        let header = UILabel()
        header.text = "Твой цифровой центр"
        header.font = .systemFont(ofSize: 15, weight: .medium)
        header.textColor = .secondaryLabel
        self.contentStack.addArrangedSubview(header)

        let statusCard = self.makeCard()
        let statusTitle = self.makeLabel("Состояние NovaGram", size: 19, weight: .bold)
        let statusText = self.makeLabel("Защита и анализ управляются тобой. Никакие чаты не анализируются автоматически.", size: 14, weight: .regular)
        statusText.numberOfLines = 0
        let statusStack = UIStackView(arrangedSubviews: [statusTitle, statusText])
        statusStack.axis = .vertical
        statusStack.spacing = 8
        statusCard.addSubview(statusStack)
        statusStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            statusStack.topAnchor.constraint(equalTo: statusCard.topAnchor, constant: 18),
            statusStack.leadingAnchor.constraint(equalTo: statusCard.leadingAnchor, constant: 18),
            statusStack.trailingAnchor.constraint(equalTo: statusCard.trailingAnchor, constant: -18),
            statusStack.bottomAnchor.constraint(equalTo: statusCard.bottomAnchor, constant: -18)
        ])
        self.contentStack.addArrangedSubview(statusCard)

        self.contentStack.addArrangedSubview(self.sectionLabel("Инструменты"))

        self.contentStack.addArrangedSubview(self.makeFeatureCard(
            symbol: "magnifyingglass",
            title: "NovaOSINT",
            detail: "Поиск публичных упоминаний в открытом вебе",
            status: "Открыть",
            opensOSINT: true
        ))
        self.contentStack.addArrangedSubview(self.makeFeatureCard(
            symbol: "shield.lefthalf.filled",
            title: "Центр безопасности",
            detail: "Проверка подозрительных сообщений и ссылок",
            status: "Готово",
            opensSecurityCenter: true
        ))
        self.contentStack.addArrangedSubview(self.makeFeatureCard(
            symbol: "person.3",
            title: "Анализ групп и каналов",
            detail: "Проверка выбранных тобой источников",
            status: "Открыть",
            opensCommunityAudit: true
        ))
        self.contentStack.addArrangedSubview(self.makeFeatureCard(
            symbol: "chart.bar",
            title: "Статистика",
            detail: "Сводки и динамика активности",
            status: "Скоро"
        ))
        self.contentStack.addArrangedSubview(self.makeFeatureCard(
            symbol: "lock.shield",
            title: "Приватность и хранение",
            detail: "Локальные данные, разрешения и защита",
            status: "Открыть",
            opensPrivacy: true
        ))

        let footer = self.makeLabel("NovaGram 2.0 • ранний прототип интерфейса", size: 12, weight: .regular)
        footer.textAlignment = .center
        footer.textColor = .tertiaryLabel
        self.contentStack.addArrangedSubview(footer)
    }

    @objc private func openSecurityCenter() {
        let securityController = NovaGramSecurityCenterViewController()
        let navigationController = UINavigationController(rootViewController: securityController)
        navigationController.modalPresentationStyle = .pageSheet
        self.present(navigationController, animated: true)
    }

    @objc private func openCommunityAudit() {
        let auditController = NovaGramCommunityAuditViewController()
        let navigationController = UINavigationController(rootViewController: auditController)
        navigationController.modalPresentationStyle = .pageSheet
        self.present(navigationController, animated: true)
    }

    @objc private func openPrivacySettings() {
        let privacyController = NovaGramPrivacyViewController()
        let navigationController = UINavigationController(rootViewController: privacyController)
        navigationController.modalPresentationStyle = .pageSheet
        self.present(navigationController, animated: true)
    }

    @objc private func openOSINT() {
        let osintController = NovaGramOSINTViewController()
        let navigationController = UINavigationController(rootViewController: osintController)
        navigationController.modalPresentationStyle = .pageSheet
        self.present(navigationController, animated: true)
    }

    private func sectionLabel(_ text: String) -> UILabel {
        let label = self.makeLabel(text, size: 20, weight: .bold)
        return label
    }

    private func makeLabel(_ text: String, size: CGFloat, weight: UIFont.Weight) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: size, weight: weight)
        label.textColor = .label
        return label
    }

    private func makeCard() -> UIView {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 18
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1 / max(self.traitCollection.displayScale, 1)
        view.layer.borderColor = UIColor.separator.withAlphaComponent(0.25).cgColor
        return view
    }

    private func makeFeatureCard(symbol: String, title: String, detail: String, status: String, opensSecurityCenter: Bool = false, opensPrivacy: Bool = false, opensOSINT: Bool = false, opensCommunityAudit: Bool = false) -> UIView {
        let card = self.makeCard()
        if opensSecurityCenter || opensPrivacy || opensOSINT || opensCommunityAudit {
            card.isUserInteractionEnabled = true
            card.accessibilityTraits = .button
            card.accessibilityLabel = title + ". " + detail
            let action: Selector
            if opensSecurityCenter {
                action = #selector(self.openSecurityCenter)
            } else if opensPrivacy {
                action = #selector(self.openPrivacySettings)
            } else if opensOSINT {
                action = #selector(self.openOSINT)
            } else {
                action = #selector(self.openCommunityAudit)
            }
            card.addGestureRecognizer(UITapGestureRecognizer(target: self, action: action))
        }
        let image = UIImageView(image: UIImage(systemName: symbol))
        image.tintColor = .systemBlue
        image.contentMode = .scaleAspectFit
        image.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 21, weight: .semibold)
        image.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = self.makeLabel(title, size: 16, weight: .semibold)
        let detailLabel = self.makeLabel(detail, size: 13, weight: .regular)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 0
        let statusLabel = self.makeLabel(status, size: 11, weight: .semibold)
        statusLabel.textColor = .systemBlue

        let labels = UIStackView(arrangedSubviews: [titleLabel, detailLabel, statusLabel])
        labels.axis = .vertical
        labels.spacing = 5
        labels.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(image)
        card.addSubview(labels)
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 17),
            image.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            image.widthAnchor.constraint(equalToConstant: 27),
            image.heightAnchor.constraint(equalToConstant: 27),
            labels.leadingAnchor.constraint(equalTo: image.trailingAnchor, constant: 15),
            labels.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -17),
            labels.topAnchor.constraint(equalTo: card.topAnchor, constant: 15),
            labels.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -15)
        ])
        return card
    }
}
