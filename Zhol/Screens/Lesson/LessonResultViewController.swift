import UIKit

// MARK: - LessonResultViewController

/// Итог урока (модальный экран): звёзды, сколько верных ответов, сколько жамбы заработано.
final class LessonResultViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var botaImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var starsLabel: UILabel!
    @IBOutlet private weak var scoreLabel: UILabel!
    @IBOutlet private weak var jambyLabel: UILabel!

    // MARK: - Properties

    /// Данные назад: замыкание сработает, когда ученик нажмёт «Картаға оралу».
    var onClose: (() -> Void)?
    private var outcome: LessonOutcome?

    func configure(outcome: LessonOutcome) {
        self.outcome = outcome
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        isModalInPresentation = true
        titleLabel.font = ZholFont.font(.bold, size: 28, style: .title1)
        starsLabel.font = ZholFont.font(.bold, size: 44, style: .largeTitle)
        jambyLabel.layer.cornerRadius = 14
        jambyLabel.layer.masksToBounds = true
        render()
    }

    private func render() {
        guard let outcome else { return }
        botaImageView.image = outcome.isPassed ? BotaPose.joy.image : BotaPose.support.image
        titleLabel.text = outcome.isPassed ? "Жарайсың!" : "Тағы байқап көр!"
        starsLabel.text = String(repeating: "★", count: outcome.stars)
            + String(repeating: "☆", count: 3 - outcome.stars)
        scoreLabel.text = "Верных ответов: \(outcome.correct) из \(outcome.total)"
            + (outcome.isPassed ? "" : "\nНужно хотя бы 50%, чтобы открыть следующий уровень.")
        jambyLabel.text = "  🪙 +\(outcome.jambyEarned) жамбы  "
    }

    // MARK: - Actions

    @IBAction private func doneTapped(_ sender: UIButton) {
        dismiss(animated: true) { [onClose] in
            onClose?()
        }
    }
}
