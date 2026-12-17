import UIKit

// MARK: - GrammarTopicCell

/// Своя ячейка списка тем. Вёрстка — в Main.storyboard (прототип ячейки с id "GrammarTopicCell").
final class GrammarTopicCell: UITableViewCell {

    static let reuseIdentifier = "GrammarTopicCell"

    // MARK: - Outlets

    @IBOutlet private weak var titleKkLabel: UILabel!
    @IBOutlet private weak var titleRuLabel: UILabel!
    @IBOutlet private weak var levelLabel: UILabel!
    @IBOutlet private weak var learnedImageView: UIImageView!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        levelLabel.layer.cornerRadius = 6
        levelLabel.layer.masksToBounds = true
    }

    /// Ячейки переиспользуются: сбрасываем всё, что могло остаться от прошлой темы.
    override func prepareForReuse() {
        super.prepareForReuse()
        titleKkLabel.text = nil
        titleRuLabel.text = nil
        levelLabel.text = nil
        learnedImageView.isHidden = true
    }

    // MARK: - Configuration

    func configure(with topic: GrammarTopicSummary, isLearned: Bool) {
        titleKkLabel.text = topic.titleKk
        titleRuLabel.text = topic.titleRu
        levelLabel.text = " \(topic.cefr.rawValue) "
        learnedImageView.isHidden = !isLearned
        accessibilityLabel = "\(topic.titleKk), \(topic.titleRu), уровень \(topic.cefr.rawValue)"
            + (isLearned ? ", изучено" : "")
    }
}
