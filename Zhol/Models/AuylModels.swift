import Foundation

// MARK: - AuylState

/// Ауыл ученика из GET /auyl: баланс жамбы и постройки.
struct AuylState: Decodable {
    let balance: Int
    let level: Int
    let maxLevel: Int
    let streakDays: Int
    let buildings: [Building]

    enum CodingKeys: String, CodingKey {
        case balance, level, buildings
        case maxLevel = "max_level"
        case streakDays = "streak_days"
    }
}

// MARK: - Building

/// Постройка ауыла: юрта, колодец, сад, табун, верблюды, базар, караван-сарай.
/// Цены и замки считает сервер, приложение только показывает.
struct Building: Decodable {
    let kind: String
    let titleKk: String
    let titleRu: String
    let section: String
    let level: Int
    let maxLevel: Int
    let nextPrice: Int?
    let locked: Bool
    let levelsLeft: Int
    let affordable: Bool

    enum CodingKeys: String, CodingKey {
        case kind, section, level, locked, affordable
        case titleKk = "title_kk"
        case titleRu = "title_ru"
        case maxLevel = "max_level"
        case nextPrice = "next_price"
        case levelsLeft = "levels_left"
    }

    /// Уровень, до которого улучшаем при покупке.
    var nextLevel: Int {
        min(level + 1, maxLevel)
    }

    var isMaxLevel: Bool {
        nextPrice == nil
    }

    var isBuilt: Bool {
        level > 0
    }

    /// Картинка из Assets: auyl_yurt_2. У ещё не построенной показываем 1-й уровень (бледно).
    var imageName: String {
        "auyl_\(kind)_\(min(max(level, 1), 3))"
    }

    var state: BuildingState {
        if locked { return .locked(levelsLeft: levelsLeft) }
        guard let nextPrice else { return .maxed }
        return affordable ? .canBuy(price: nextPrice) : .tooExpensive(price: nextPrice)
    }
}

// MARK: - BuildingState

enum BuildingState {
    case locked(levelsLeft: Int)
    case canBuy(price: Int)
    case tooExpensive(price: Int)
    case maxed

    var text: String {
        switch self {
        case .locked(let levelsLeft):
            return "🔒 ещё \(levelsLeft) ур."
        case .canBuy(let price), .tooExpensive(let price):
            return "\(price) жамбы"
        case .maxed:
            return "Максимум ✓"
        }
    }
}
