import Foundation

// MARK: - CEFRLevel

/// Уровень владения языком по шкале CEFR. Сервер присылает строку "A1", "A2", ...
/// rawValue совпадает с ней, поэтому Codable работает без CodingKeys.
enum CEFRLevel: String, Codable, CaseIterable {
    case a1 = "A1"
    case a2 = "A2"
    case b1 = "B1"
    case b2 = "B2"

    /// Подпись для экрана: «A1 · начальный».
    var title: String {
        switch self {
        case .a1: return "A1 · начальный"
        case .a2: return "A2 · базовый"
        case .b1: return "B1 · средний"
        case .b2: return "B2 · выше среднего"
        }
    }
}
