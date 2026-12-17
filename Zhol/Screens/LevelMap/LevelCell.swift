import UIKit

// MARK: - LevelCell

/// Своя ячейка уровня на карте: номер, название, описание, звёзды, замок.
/// Вёрстка — в Main.storyboard (прототип "LevelCell").
final class LevelCell: UITableViewCell {

    static let reuseIdentifier = "LevelCell"

    // MARK: - Outlets

    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var orderLabel: UILabel!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var starsLabel: UILabel!
    @IBOutlet private weak var progressLabel: UILabel!
    @IBOutlet private weak var lockImageView: UIImageView!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        cardView.applyCardStyle()
        orderLabel.layer.cornerRadius = 22
        orderLabel.layer.masksToBounds = true
        titleLabel.font = ZholFont.font(.semibold, size: 17, style: .headline)
        orderLabel.font = ZholFont.font(.bold, size: 18, style: .headline)
    }

    /// Ячейки переиспользуются: сбрасываем всё, что могло остаться от другого уровня (замок, звёзды, цвета).
    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        descriptionLabel.text = nil
        starsLabel.text = nil
        progressLabel.text = nil
        lockImageView.isHidden = true
        cardView.alpha = 1
    }

    // MARK: - Configuration

    func configure(with level: Level, isCurrent: Bool) {
        orderLabel.text = "\(level.order)"
        titleLabel.text = level.title
        descriptionLabel.text = level.description
        starsLabel.text = level.starsText
        progressLabel.text = level.progressText
        lockImageView.isHidden = level.unlocked

        // Текущий уровень (открыт, но ещё без звёзд) выделен цветом, закрытые — бледные.
        orderLabel.backgroundColor = isCurrent ? ZholColor.primary : (level.unlocked ? ZholColor.rewardSoft : ZholColor.locked)
        orderLabel.textColor = isCurrent ? .white : ZholColor.ink
        cardView.layer.borderColor = (isCurrent ? ZholColor.primary : ZholColor.line).cgColor
        cardView.alpha = level.unlocked ? 1 : 0.6
        selectionStyle = level.unlocked ? .default : .none

        accessibilityLabel = "Уровень \(level.order), \(level.title), звёзд: \(level.stars)"
            + (level.unlocked ? "" : ", закрыт")
    }
}
