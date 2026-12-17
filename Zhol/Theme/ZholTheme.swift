import UIKit

// MARK: - ZholColor

/// Цвета дизайн-системы «Жол 2.0» (как в дипломной версии). Сами цвета лежат в Assets.xcassets.
enum ZholColor {
    static let primary = UIColor(named: "ZholPrimary") ?? .systemTeal
    static let primarySoft = UIColor(named: "ZholPrimarySoft") ?? .secondarySystemBackground
    static let background = UIColor(named: "ZholBackground") ?? .systemBackground
    static let ink = UIColor(named: "ZholInk") ?? .label
    static let inkSecondary = UIColor(named: "ZholInkSecondary") ?? .secondaryLabel
    static let reward = UIColor(named: "ZholReward") ?? .systemOrange
    static let rewardSoft = UIColor(named: "ZholRewardSoft") ?? .systemYellow
    static let rewardInk = UIColor(named: "ZholRewardInk") ?? .systemOrange
    static let ok = UIColor(named: "ZholOk") ?? .systemGreen
    static let okSoft = UIColor(named: "ZholOkSoft") ?? .systemGreen
    static let err = UIColor(named: "ZholErr") ?? .systemRed
    static let errSoft = UIColor(named: "ZholErrSoft") ?? .systemRed
    static let surface = UIColor(named: "ZholSurface") ?? .white
    static let line = UIColor(named: "ZholLine") ?? .separator
    static let locked = UIColor(named: "ZholLocked") ?? .systemGray5
}

// MARK: - ZholFont

/// Шрифт Onest (как в дипломной версии) с поддержкой системного размера текста.
enum ZholFont {
    enum Weight: String {
        case regular = "Onest-Regular"
        case medium = "Onest-Medium"
        case semibold = "Onest-SemiBold"
        case bold = "Onest-Bold"

        var systemWeight: UIFont.Weight {
            switch self {
            case .regular: return .regular
            case .medium: return .medium
            case .semibold: return .semibold
            case .bold: return .bold
            }
        }
    }

    static func font(_ weight: Weight, size: CGFloat, style: UIFont.TextStyle = .body) -> UIFont {
        let base = UIFont(name: weight.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight.systemWeight)
        return UIFontMetrics(forTextStyle: style).scaledFont(for: base)
    }
}

// MARK: - BotaPose

/// Верблюжонок Бота — маскот «Жол». Картинки bota_<поза> в Assets.xcassets.
enum BotaPose: String {
    case hello, joy, support, think, wow, point

    var image: UIImage? {
        UIImage(named: "bota_\(rawValue)")
    }
}

// MARK: - SceneZone

/// Зона карты для шапки урока — то же правило, что в дипломной версии:
/// последние 5 уровней — горы, 5 перед ними — река, остальные поровну делят пустыня и степь.
enum SceneZone: String {
    case desert, steppe, river, mountains

    static func forLevel(index: Int, total: Int) -> SceneZone {
        let zoneLevels = 5
        guard total > 0, index >= 0 else { return .desert }
        if index >= total - zoneLevels { return .mountains }
        if index >= total - 2 * zoneLevels { return .river }
        let rest = total - 2 * zoneLevels
        return index >= rest / 2 ? .steppe : .desert
    }

    var image: UIImage? {
        UIImage(named: "scene_\(rawValue)")
    }
}

// MARK: - ZholAppearance

enum ZholAppearance {
    /// Общий вид навигации и таб-бара для всего приложения.
    static func apply() {
        let navigation = UINavigationBarAppearance()
        navigation.configureWithOpaqueBackground()
        navigation.backgroundColor = ZholColor.background
        navigation.shadowColor = .clear
        navigation.titleTextAttributes = [
            .font: ZholFont.font(.semibold, size: 17, style: .headline),
            .foregroundColor: ZholColor.ink
        ]
        UINavigationBar.appearance().standardAppearance = navigation
        UINavigationBar.appearance().scrollEdgeAppearance = navigation
        UINavigationBar.appearance().tintColor = ZholColor.primary

        let tabBar = UITabBarAppearance()
        tabBar.configureWithOpaqueBackground()
        tabBar.backgroundColor = ZholColor.surface
        UITabBar.appearance().standardAppearance = tabBar
        UITabBar.appearance().scrollEdgeAppearance = tabBar
        UITabBar.appearance().tintColor = ZholColor.primary
    }
}

// MARK: - UIView + card style

extension UIView {
    /// Карточка «Жол»: скруглённые углы и тонкая рамка. Один метод для всех экранов.
    func applyCardStyle(cornerRadius: CGFloat = 18, borderColor: UIColor = ZholColor.line) {
        layer.cornerRadius = cornerRadius
        layer.borderWidth = 1
        layer.borderColor = borderColor.cgColor
        layer.masksToBounds = true
    }
}
