import UIKit

// MARK: - LetterCell

/// Своя ячейка коллекции букв. Вёрстка — в Main.storyboard (прототип с id "LetterCell").
final class LetterCell: UICollectionViewCell {

    static let reuseIdentifier = "LetterCell"

    // MARK: - Outlets

    @IBOutlet private weak var upperLabel: UILabel!
    @IBOutlet private weak var lowerLabel: UILabel!
    @IBOutlet private weak var specificImageView: UIImageView!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        contentView.layer.cornerRadius = 12
        contentView.layer.masksToBounds = true
    }

    /// Звёздочка есть только у 9 казахских букв. Без сброса она «переезжала» бы
    /// на другие буквы при прокрутке, потому что ячейки переиспользуются.
    override func prepareForReuse() {
        super.prepareForReuse()
        upperLabel.text = nil
        lowerLabel.text = nil
        specificImageView.isHidden = true
        contentView.backgroundColor = nil
    }

    // MARK: - Configuration

    func configure(with letter: Letter) {
        upperLabel.text = letter.upper
        lowerLabel.text = letter.lower
        upperLabel.textColor = letter.harmonyClass.color
        specificImageView.isHidden = !letter.isKazakhSpecific
        contentView.backgroundColor = letter.harmonyClass.color.withAlphaComponent(0.12)
        accessibilityLabel = "Буква \(letter.upper), \(letter.harmonyClass.title)"
    }
}
