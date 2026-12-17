import UIKit

// MARK: - LevelMapViewController

/// Вкладка «Жол»: карта уровней A1/A2 со звёздами и замками, приветствие Боты и баланс жамбы.
final class LevelMapViewController: UIViewController {

    private enum Segue: String {
        case showLesson
    }

    /// Раздел карты: A1 или A2 и его уровни.
    private struct LevelSection {
        let title: String
        let levels: [Level]
    }

    // MARK: - Outlets

    @IBOutlet private weak var botaImageView: UIImageView!
    @IBOutlet private weak var greetingLabel: UILabel!
    @IBOutlet private weak var balanceLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - Properties

    private let service = LearningService()
    private let authService = AuthService()
    private let tokenStore = TokenStore()

    private var levels: [Level] = []
    private var sections: [LevelSection] = []

    private lazy var status = StatusPresenter(
        contentView: tableView,
        spinner: spinner,
        messageView: messageStackView,
        messageLabel: messageLabel,
        retryButton: retryButton
    )

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        botaImageView.image = BotaPose.hello.image
        greetingLabel.font = ZholFont.font(.bold, size: 24, style: .title2)
        balanceLabel.font = ZholFont.font(.semibold, size: 15, style: .subheadline)
        balanceLabel.layer.cornerRadius = 14
        balanceLabel.layer.masksToBounds = true
        if tokenStore.isLoggedIn {
            reloadAll()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Показать модальный экран можно только когда наш экран уже на месте.
        if !tokenStore.isLoggedIn {
            presentLogin(delegate: self)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Баланс мог измениться в ауыле — обновляем шапку при каждом возвращении на карту.
        if tokenStore.isLoggedIn {
            loadBalance()
        }
    }

    // MARK: - Loading

    private func reloadAll() {
        loadGreeting()
        loadBalance()
        loadLevels()
    }

    private func loadLevels() {
        status.show(.loading)
        service.fetchLevels { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let levels):
                self.display(levels)
            case .failure(.unauthorized):
                self.handleUnauthorized()
            case .failure(let error):
                self.status.show(.failed(message: error.userMessage))
            }
        }
    }

    private func loadGreeting() {
        service.fetchProfile { [weak self] result in
            if case .success(let profile) = result {
                self?.greetingLabel.text = "Сәлем, \(profile.name)!"
            }
        }
    }

    private func loadBalance() {
        service.fetchJamby { [weak self] result in
            if case .success(let jamby) = result {
                self?.balanceLabel.text = "  🪙 \(jamby.balance) жамбы  "
            }
        }
    }

    /// Группируем уровни по разделам A1/A2 через словарь «раздел → уровни».
    private func display(_ levels: [Level]) {
        self.levels = levels.sorted { $0.order < $1.order }
        let grouped = Dictionary(grouping: self.levels, by: { $0.cefrSection })
        sections = grouped.keys.sorted().map { key in
            LevelSection(title: "Деңгей \(key)", levels: grouped[key] ?? [])
        }
        tableView.reloadData()
        status.show(levels.isEmpty ? .empty(message: "Уровней пока нет.") : .loaded)
        scrollToCurrentLevel()
    }

    /// Текущий уровень — первый открытый без звёзд.
    private var currentLevelID: Int? {
        levels.first { $0.unlocked && $0.stars == 0 }?.id
    }

    private func scrollToCurrentLevel() {
        guard let currentLevelID else { return }
        for (sectionIndex, section) in sections.enumerated() {
            if let row = section.levels.firstIndex(where: { $0.id == currentLevelID }) {
                tableView.scrollToRow(at: IndexPath(row: row, section: sectionIndex), at: .middle, animated: false)
                return
            }
        }
    }

    private func handleUnauthorized() {
        authService.signOut()
        status.show(.failed(message: APIError.unauthorized.userMessage))
        presentLogin(delegate: self)
    }

    private func level(at indexPath: IndexPath) -> Level {
        sections[indexPath.section].levels[indexPath.row]
    }

    // MARK: - Actions

    @IBAction private func retryTapped(_ sender: UIButton) {
        if tokenStore.isLoggedIn {
            reloadAll()
        } else {
            presentLogin(delegate: self)
        }
    }

    @IBAction private func logoutTapped(_ sender: UIBarButtonItem) {
        let alert = UIAlertController(title: "Шығу", message: "Выйти из аккаунта «Жол»?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Выйти", style: .destructive) { [weak self] _ in
            guard let self else { return }
            self.authService.signOut()
            self.presentLogin(delegate: self)
        })
        present(alert, animated: true)
    }

    // MARK: - Navigation

    /// Закрытый уровень не открываем: Бота подсказывает, что сначала нужен предыдущий.
    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        guard
            let cell = sender as? UITableViewCell,
            let indexPath = tableView.indexPath(for: cell)
        else { return true }
        guard level(at: indexPath).unlocked else {
            botaImageView.image = BotaPose.think.image
            greetingLabel.text = "Алдымен алдыңғы деңгейді өт!"
            return false
        }
        return true
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard
            Segue(rawValue: segue.identifier ?? "") == .showLesson,
            let lesson = segue.destination as? LessonViewController,
            let cell = sender as? UITableViewCell,
            let indexPath = tableView.indexPath(for: cell)
        else { return }

        let selected = level(at: indexPath)
        let index = levels.firstIndex { $0.id == selected.id } ?? 0
        // Данные вперёд: уровень и зона карты для картинки в шапке урока.
        lesson.configure(level: selected, zone: SceneZone.forLevel(index: index, total: levels.count))
        // Данные назад: делегат узнает, что урок пройден.
        lesson.delegate = self
    }
}

// MARK: - UITableViewDataSource

extension LevelMapViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections[section].levels.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        sections[section].title
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // as! допустим: это наша ячейка, зарегистрированная в Storyboard под этим идентификатором.
        let cell = tableView.dequeueReusableCell(withIdentifier: LevelCell.reuseIdentifier, for: indexPath) as! LevelCell
        let item = level(at: indexPath)
        cell.configure(with: item, isCurrent: item.id == currentLevelID)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension LevelMapViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - LoginViewControllerDelegate

extension LevelMapViewController: LoginViewControllerDelegate {

    func loginViewControllerDidLogIn(_ controller: LoginViewController) {
        botaImageView.image = BotaPose.hello.image
        reloadAll()
    }
}

// MARK: - LessonViewControllerDelegate

extension LevelMapViewController: LessonViewControllerDelegate {

    /// Урок пройден: перезагружаем карту — у уровня появились звёзды, мог открыться следующий.
    func lessonViewController(_ controller: LessonViewController, didFinish outcome: LessonOutcome) {
        botaImageView.image = outcome.isPassed ? BotaPose.joy.image : BotaPose.support.image
        greetingLabel.text = outcome.isPassed ? "Жарайсың! Келесі деңгей ашылды." : "Тағы бір рет көрейік!"
        loadBalance()
        loadLevels()
    }
}
