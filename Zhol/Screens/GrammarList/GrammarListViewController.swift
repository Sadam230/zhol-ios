import UIKit

// MARK: - GrammarListViewController

/// Экран 1: список тем грамматики, загруженный с сервера. Поиск, фильтр, переход к теме.
final class GrammarListViewController: UIViewController {

    /// Идентификаторы переходов из Main.storyboard.
    private enum Segue: String {
        case showTopic
        case showFilter
    }

    /// Группа строк таблицы: раздел и подходящие под фильтр темы.
    private struct TopicGroup {
        let title: String
        let topics: [GrammarTopicSummary]
    }

    // MARK: - Outlets

    @IBOutlet private weak var searchField: UITextField!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!
    @IBOutlet private weak var filterButton: UIBarButtonItem!

    // MARK: - Properties

    private let service = GrammarService()
    private let store = LearnedTopicsStore()

    /// nil — данные ещё не загружены.
    private var sections: [GrammarSection]?
    private var visibleGroups: [TopicGroup] = []

    private var filter = GrammarFilter() {
        didSet { applyFilter() }
    }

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
        searchField.delegate = self
        loadSections()
    }

    // MARK: - Loading

    private func loadSections() {
        status.show(.loading)
        service.fetchSections { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let sections):
                self.sections = sections
                self.applyFilter()
            case .failure(let error):
                self.status.show(.failed(message: error.userMessage))
            }
        }
    }

    /// Пересобирает видимые строки из загруженных данных, поиска и фильтра.
    private func applyFilter() {
        updateFilterButton()
        guard let sections else { return }

        let query = (searchField.text ?? "").trimmingCharacters(in: .whitespaces).lowercased()
        visibleGroups = sections.compactMap { section in
            let topics = section.topics.filter { topic in
                topic.matches(query: query)
                    && filter.allows(topic, isLearned: store.isLearned(topic.id))
            }
            return topics.isEmpty ? nil : TopicGroup(title: section.titleRu, topics: topics)
        }

        tableView.reloadData()
        if visibleGroups.isEmpty {
            status.show(.empty(message: "Ничего не найдено. Измените поиск или фильтр."))
        } else {
            status.show(.loaded)
        }
    }

    private func updateFilterButton() {
        filterButton.title = filter.isActive ? "Фильтр ●" : "Фильтр"
    }

    private func topic(at indexPath: IndexPath) -> GrammarTopicSummary {
        visibleGroups[indexPath.section].topics[indexPath.row]
    }

    // MARK: - Data passed back from the detail screen

    private func updateLearned(_ isLearned: Bool, topicID: String) {
        store.setLearned(isLearned, topicID: topicID)
        applyFilter()
    }

    // MARK: - Actions

    @IBAction private func searchChanged(_ sender: UITextField) {
        applyFilter()
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadSections()
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch Segue(rawValue: segue.identifier ?? "") {
        case .showTopic:
            guard
                let detail = segue.destination as? TopicDetailViewController,
                let cell = sender as? UITableViewCell,
                let indexPath = tableView.indexPath(for: cell)
            else { return }
            let selected = topic(at: indexPath)
            // Данные вперёд: краткая карточка темы и отметка «изучено».
            detail.configure(topic: selected, isLearned: store.isLearned(selected.id))
            // Данные назад: замыкание сработает, когда пользователь нажмёт кнопку на экране темы.
            detail.onLearnedChange = { [weak self] topicID, isLearned in
                self?.updateLearned(isLearned, topicID: topicID)
            }
        case .showFilter:
            guard
                let navigation = segue.destination as? UINavigationController,
                let filterScreen = navigation.topViewController as? FilterViewController
            else { return }
            filterScreen.configure(with: filter)
            filterScreen.delegate = self
        case nil:
            break
        }
    }
}

// MARK: - UITableViewDataSource

extension GrammarListViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        visibleGroups.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visibleGroups[section].topics.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        visibleGroups[section].title
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // as! допустим: это наша ячейка, зарегистрированная в Storyboard под этим идентификатором.
        let cell = tableView.dequeueReusableCell(
            withIdentifier: GrammarTopicCell.reuseIdentifier,
            for: indexPath
        ) as! GrammarTopicCell
        let item = topic(at: indexPath)
        cell.configure(with: item, isLearned: store.isLearned(item.id))
        return cell
    }
}

// MARK: - UITableViewDelegate

extension GrammarListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // Переход делает segue из Storyboard, здесь только снимаем выделение.
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension GrammarListViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - FilterViewControllerDelegate

extension GrammarListViewController: FilterViewControllerDelegate {

    func filterViewController(_ controller: FilterViewController, didApply filter: GrammarFilter) {
        self.filter = filter
    }
}
