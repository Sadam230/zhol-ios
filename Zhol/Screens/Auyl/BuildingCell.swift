import UIKit

// MARK: - BuildingCell

/// Своя ячейка постройки ауыла: картинка, название, уровень, цена или замок.
/// Вёрстка — в Main.storyboard (прототип "BuildingCell").
final class BuildingCell: UICollectionViewCell {

    static let reuseIdentifier = "BuildingCell"

    // MARK: - Outlets

    @IBOutlet private weak var buildingImageView: UIImageView!
    @IBOutlet private weak var titleKkLabel: UILabel!
    @IBOutlet private weak var titleRuLabel: UILabel!
    @IBOutlet private weak var levelLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        contentView.applyCardStyle()
        contentView.backgroundColor = ZholColor.surface
        titleKkLabel.font = ZholFont.font(.semibold, size: 16, style: .headline)
        priceLabel.layer.cornerRadius = 10
        priceLabel.layer.masksToBounds = true
    }

    /// Ячейки переиспользуются: без сброса у другой постройки могла бы остаться чужая картинка.
    override func prepareForReuse() {
        super.prepareForReuse()
        buildingImageView.image = nil
        buildingImageView.alpha = 1
        titleKkLabel.text = nil
        titleRuLabel.text = nil
        levelLabel.text = nil
        priceLabel.text = nil
    }

    // MARK: - Configuration

    func configure(with building: Building) {
        buildingImageView.image = UIImage(named: building.imageName)
        // Ещё не построенная постройка — полупрозрачная, как «чертёж».
        buildingImageView.alpha = building.isBuilt ? 1 : 0.35
        titleKkLabel.text = building.titleKk
        titleRuLabel.text = building.titleRu
        levelLabel.text = building.isBuilt ? "Деңгей \(building.level)/\(building.maxLevel)" : "Салынбаған"
        priceLabel.text = "  \(building.state.text)  "

        switch building.state {
        case .canBuy:
            priceLabel.backgroundColor = ZholColor.reward
            priceLabel.textColor = ZholColor.ink
        case .tooExpensive:
            priceLabel.backgroundColor = ZholColor.rewardSoft
            priceLabel.textColor = ZholColor.rewardInk
        case .locked:
            priceLabel.backgroundColor = ZholColor.locked
            priceLabel.textColor = ZholColor.inkSecondary
        case .maxed:
            priceLabel.backgroundColor = ZholColor.okSoft
            priceLabel.textColor = ZholColor.ok
        }
        accessibilityLabel = "\(building.titleRu), \(levelLabel.text ?? ""), \(building.state.text)"
    }
}
