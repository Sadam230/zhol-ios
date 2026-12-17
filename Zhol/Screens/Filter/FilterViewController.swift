import UIKit

// MARK: - FilterViewControllerDelegate

/// Свой протокол-делегат: экран фильтра сообщает списку выбранные настройки.
/// AnyObject — чтобы ссылку на делегата можно было сделать weak и не получить цикл удержания.
protocol FilterViewControllerDelegate: AnyObject {
    func filterViewController(_ controller: FilterViewController, didApply filter: GrammarFilter)
}

// MARK: - FilterViewController

/// Экран 3: фильтр списка тем. Показывается модально, результат уходит назад через делегат.
final class FilterViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var levelControl: UISegmentedControl!
    @IBOutlet private weak var onlyNotLearnedSwitch: UISwitch!
    @IBOutlet private weak var summaryLabel: UILabel!

    // MARK: - Properties

    weak var delegate: FilterViewControllerDelegate?

    private var filter = GrammarFilter()
    private let levels = CEFRLevel.allCases

    // MARK: - Configuration

    func configure(with filter: GrammarFilter) {
        self.filter = filter
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupLevelControl()
        render()
    }

    /// Сегменты строятся из enum, чтобы новый уровень не пришлось добавлять в двух местах.
    private func setupLevelControl() {
        levelControl.removeAllSegments()
        levelControl.insertSegment(withTitle: "Все", at: 0, animated: false)
        for (index, level) in levels.enumerated() {
            levelControl.insertSegment(withTitle: level.rawValue, at: index + 1, animated: false)
        }
    }

    private func render() {
        if let level = filter.level, let index = levels.firstIndex(of: level) {
            levelControl.selectedSegmentIndex = index + 1
        } else {
            levelControl.selectedSegmentIndex = 0
        }
        onlyNotLearnedSwitch.isOn = filter.onlyNotLearned

        let levelText = filter.level?.title ?? "все уровни"
        let learnedText = filter.onlyNotLearned ? "только неизученные темы" : "все темы"
        summaryLabel.text = "Будут показаны: \(levelText), \(learnedText)."
    }

    // MARK: - Actions

    @IBAction private func levelChanged(_ sender: UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        filter.level = (1...levels.count).contains(index) ? levels[index - 1] : nil
        render()
    }

    @IBAction private func onlyNotLearnedChanged(_ sender: UISwitch) {
        filter.onlyNotLearned = sender.isOn
        render()
    }

    @IBAction private func resetTapped(_ sender: UIButton) {
        filter = GrammarFilter()
        render()
    }

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    @IBAction private func applyTapped(_ sender: UIBarButtonItem) {
        delegate?.filterViewController(self, didApply: filter)
        dismiss(animated: true)
    }
}
