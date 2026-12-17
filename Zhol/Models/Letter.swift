import UIKit

// MARK: - Letter

/// Буква казахского алфавита из ответа GET /alphabet.
struct Letter: Decodable {
    let position: Int
    let upper: String
    let lower: String
    let kind: LetterKind
    let harmonyClass: HarmonyClass
    let isKazakhSpecific: Bool
    let note: String?

    enum CodingKeys: String, CodingKey {
        case position, upper, lower, kind, note
        case harmonyClass = "harmony_class"
        case isKazakhSpecific = "is_kazakh_specific"
    }
}

// MARK: - LetterKind

enum LetterKind: String, Decodable {
    case vowel
    case consonant
    case sign

    var title: String {
        switch self {
        case .vowel: return "Гласная"
        case .consonant: return "Согласная"
        case .sign: return "Знак"
        }
    }
}

// MARK: - HarmonyClass

/// Класс буквы по закону сингармонизма: твёрдая (жуан), мягкая (жіңішке) или нейтральная.
enum HarmonyClass: String, Decodable {
    case zhuan
    case zhinishke
    case neutral

    var title: String {
        switch self {
        case .zhuan: return "Твёрдая (жуан)"
        case .zhinishke: return "Мягкая (жіңішке)"
        case .neutral: return "Нейтральная"
        }
    }

    /// Цвет карточки буквы — как в приложении «Жол»: красный, синий, серый.
    var color: UIColor {
        switch self {
        case .zhuan: return .systemRed
        case .zhinishke: return .systemBlue
        case .neutral: return .systemGray
        }
    }
}
