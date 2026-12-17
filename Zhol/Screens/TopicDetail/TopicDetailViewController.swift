import UIKit

// MARK: - TopicDetailViewController

/// Экран 2: тема целиком. Открывается нажатием на строку списка (push в UINavigationController).
final class TopicDetailViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var titleKkLabel: UILabel!
    @IBOutlet private weak var titleRuLabel: UILabel!
    @IBOutlet private weak var metaLabel: UILabel!
    @IBOutlet private weak var contentTextView: UITextView!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!
    @IBOutlet private weak var learnedButton: UIButton!

    // MARK: - Properties

    /// Данные назад на экран списка: id темы и новое значение «изучено».
    var onLearnedChange: ((String, Bool) -> Void)?

    private let service = GrammarService()
    private var summary: GrammarTopicSummary?
    private var isLearned = false

    private lazy var status = StatusPresenter(
        contentView: contentTextView,
        spinner: spinner,
        messageView: messageStackView,
        messageLabel: messageLabel,
        retryButton: retryButton
    )

    // MARK: - Configuration

    /// Вызывается списком до показа экрана (данные вперёд).
    func configure(topic: GrammarTopicSummary, isLearned: Bool) {
        summary = topic
        self.isLearned = isLearned
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        contentTextView.textContainerInset = UIEdgeInsets(top: 8, left: 0, bottom: 8, right: 0)
        contentTextView.textContainer.lineFragmentPadding = 0

        guard let summary else {
            learnedButton.isHidden = true
            status.show(.failed(message: "Тема не выбрана."))
            retryButton.isHidden = true
            return
        }
        titleKkLabel.text = summary.titleKk
        titleRuLabel.text = summary.titleRu
        metaLabel.text = summary.cefr.title
        updateLearnedButton()
        loadTopic(id: summary.id)
    }

    // MARK: - Loading

    private func loadTopic(id: String) {
        status.show(.loading)
        service.fetchTopic(id: id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let topic):
                self.metaLabel.text = "\(topic.cefr.title) · \(topic.section.titleRu)"
                self.contentTextView.attributedText = TopicTextBuilder.makeText(for: topic)
                self.contentTextView.setContentOffset(.zero, animated: false)
                self.status.show(.loaded)
            case .failure(let error):
                self.status.show(.failed(message: error.userMessage))
            }
        }
    }

    private func updateLearnedButton() {
        let title = isLearned ? "Изучено ✓  Снять отметку" : "Отметить как изученную"
        learnedButton.configuration?.title = title
        learnedButton.configuration?.baseBackgroundColor = isLearned ? UIColor.systemGreen : UIColor.tintColor
    }

    // MARK: - Actions

    @IBAction private func learnedTapped(_ sender: UIButton) {
        guard let summary else { return }
        isLearned.toggle()
        updateLearnedButton()
        onLearnedChange?(summary.id, isLearned)
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        guard let summary else { return }
        loadTopic(id: summary.id)
    }
}
