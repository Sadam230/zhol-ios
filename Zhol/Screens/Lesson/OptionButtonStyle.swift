import UIKit

// MARK: - OptionStyle

/// Как выглядит кнопка варианта ответа.
enum OptionStyle {
    case normal
    case selected
    case correct
    case wrong
    /// Слово уже взято в «собери предложение».
    case used

    var background: UIColor {
        switch self {
        case .normal, .used: return ZholColor.surface
        case .selected: return ZholColor.primarySoft
        case .correct: return ZholColor.okSoft
        case .wrong: return ZholColor.errSoft
        }
    }

    var border: UIColor {
        switch self {
        case .normal, .used: return ZholColor.line
        case .selected: return ZholColor.primary
        case .correct: return ZholColor.ok
        case .wrong: return ZholColor.err
        }
    }

    var foreground: UIColor {
        self == .used ? ZholColor.inkSecondary.withAlphaComponent(0.4) : ZholColor.ink
    }
}

// MARK: - UIButton + option style

extension UIButton {
    /// Оформление варианта ответа в стиле «Жол». Одна функция для всех кнопок урока.
    func applyOptionStyle(_ style: OptionStyle, title: String) {
        var config = UIButton.Configuration.plain()
        config.title = title
        config.baseForegroundColor = style.foreground
        config.titleAlignment = .center
        config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var updated = attributes
            updated.font = ZholFont.font(.medium, size: 17)
            return updated
        }
        var background = UIBackgroundConfiguration.clear()
        background.backgroundColor = style.background
        background.strokeColor = style.border
        background.strokeWidth = style == .normal || style == .used ? 1 : 2
        background.cornerRadius = 14
        config.background = background
        configuration = config
    }
}
