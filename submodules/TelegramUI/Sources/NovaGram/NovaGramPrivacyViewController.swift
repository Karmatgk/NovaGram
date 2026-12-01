import UIKit

/// Explains NovaGram's current data handling and offers an explicit reset of
/// secrets stored under NovaGram's dedicated Keychain service.
public final class NovaGramPrivacyViewController: UIViewController {
    private let stack = UIStackView()

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Приватность и хранение"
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
        self.stack.axis = .vertical
        self.stack.spacing = 14
        self.stack.translatesAutoresizingMaskIntoConstraints = false

        self.view.addSubview(scroll)
        scroll.addSubview(self.stack)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            self.stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 20),
            self.stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 20),
            self.stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -20),
            self.stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -24)
        ])

        self.stack.addArrangedSubview(self.makeHeading("Как обрабатываются данные"))
        self.stack.addArrangedSubview(self.makeInfoCard(
            title: "Проверка сообщений",
            detail: "Текст, который ты вручную вставляешь в Центр безопасности, анализируется локально и не сохраняется приложением."
        ))
        self.stack.addArrangedSubview(self.makeInfoCard(
            title: "Чаты и каналы",
            detail: "Автоматическое чтение и фоновое сканирование чатов, групп и каналов не включены."
        ))
        self.stack.addArrangedSubview(self.makeInfoCard(
            title: "OSINT и история поиска",
            detail: "Поиск по публичному вебу запускается вручную. Заметки об источниках хранятся только в памяти экрана до его закрытия; постоянная история не включена."
        ))
        self.stack.addArrangedSubview(self.makeInfoCard(
            title: "Секреты приложения",
            detail: "Для секретов предусмотрено отдельное хранилище iOS Keychain. Оно не является хранилищем переписок и не затрагивает Keychain других приложений."
        ))

        let warning = UILabel()
        warning.text = "Важно: экран показывает фактические границы текущей версии. Он не означает, что все будущие функции уже защищены или реализованы."
        warning.font = .preferredFont(forTextStyle: .footnote)
        warning.textColor = .secondaryLabel
        warning.numberOfLines = 0
        self.stack.addArrangedSubview(warning)

        self.stack.addArrangedSubview(self.makeHeading("Управление данными"))
        let resetButton = UIButton(type: .system)
        resetButton.setTitle("Удалить секреты NovaGram из Keychain", for: .normal)
        resetButton.setTitleColor(.systemRed, for: .normal)
        resetButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        resetButton.backgroundColor = .secondarySystemGroupedBackground
        resetButton.layer.cornerRadius = 12
        resetButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 50).isActive = true
        resetButton.addTarget(self, action: #selector(self.confirmReset), for: .touchUpInside)
        self.stack.addArrangedSubview(resetButton)

        let resetNote = UILabel()
        resetNote.text = "Сброс удаляет только записи сервиса NovaGram. Он не удаляет аккаунт Telegram, переписки, медиафайлы или настройки iOS."
        resetNote.font = .preferredFont(forTextStyle: .footnote)
        resetNote.textColor = .secondaryLabel
        resetNote.numberOfLines = 0
        self.stack.addArrangedSubview(resetNote)
    }

    @objc private func confirmReset() {
        let alert = UIAlertController(
            title: "Удалить секреты NovaGram?",
            message: "Будут удалены все записи из отдельного Keychain-сервиса NovaGram. Это действие нельзя отменить.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Удалить", style: .destructive) { [weak self] _ in
            do {
                try NovaGramKeychainStore.shared.deleteAll()
                self?.showResetResult(success: true)
            } catch {
                self?.showResetResult(success: false)
            }
        })
        self.present(alert, animated: true)
    }

    private func showResetResult(success: Bool) {
        let alert = UIAlertController(
            title: success ? "Готово" : "Не удалось удалить",
            message: success
                ? "Секреты из хранилища NovaGram удалены."
                : "Keychain вернул ошибку. Данные не считаются удалёнными; попробуй позже.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "ОК", style: .default))
        self.present(alert, animated: true)
    }

    private func makeHeading(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .title3)
        label.textColor = .label
        return label
    }

    private func makeInfoCard(title: String, detail: String) -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 14
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textColor = .label
        let detailLabel = UILabel()
        detailLabel.text = detail
        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 0
        let content = UIStackView(arrangedSubviews: [titleLabel, detailLabel])
        content.axis = .vertical
        content.spacing = 6
        content.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: card.topAnchor, constant: 15),
            content.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 15),
            content.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -15),
            content.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -15)
        ])
        return card
    }
}