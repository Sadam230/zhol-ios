import Foundation

// MARK: - Auth

struct FirebaseAuthResponse: Decodable {
    let idToken: String
}

struct AuthResult: Decodable {
    let userID: Int
    let accessToken: String

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case accessToken = "access_token"
    }
}

// MARK: - Profile

struct UserProfile: Decodable {
    let id: Int
    let name: String
}

struct JambySummary: Decodable {
    let balance: Int
    let today: Int
}

// MARK: - Level

/// Уровень на карте «Жол» из GET /levels/progress.
struct Level: Decodable {
    let id: Int
    let title: String
    let cefrSection: String
    let order: Int
    let description: String
    let exerciseCount: Int
    let completedCount: Int
    let stars: Int
    let unlocked: Bool

    enum CodingKeys: String, CodingKey {
        case id, title, order, description, stars, unlocked
        case cefrSection = "cefr_section"
        case exerciseCount = "exercise_count"
        case completedCount = "completed_count"
    }

    /// «★★☆» — три позиции, закрашено столько, сколько звёзд.
    var starsText: String {
        String(repeating: "★", count: stars) + String(repeating: "☆", count: max(0, 3 - stars))
    }

    var progressText: String {
        "\(completedCount)/\(exerciseCount)"
    }
}

// MARK: - Exercise

enum ExerciseType: String, Decodable {
    case choice
    case reading
    case build
    case listen

    /// Какие типы iOS-версия умеет показывать.
    var isSupported: Bool {
        switch self {
        case .choice, .reading, .build: return true
        case .listen: return false
        }
    }
}

/// Задание урока из GET /levels/{id}/exercises.
struct Exercise: Decodable {
    let id: Int
    let prompt: String
    let promptRu: String?
    let options: [String]
    let type: ExerciseType
    let passage: Passage?

    enum CodingKeys: String, CodingKey {
        case id, prompt, options, passage
        case promptRu = "prompt_ru"
        case type = "exercise_type"
    }
}

/// Текст для чтения: к нему относятся вопросы типа reading.
struct Passage: Decodable {
    let textKk: String
    let translationRu: String?

    enum CodingKeys: String, CodingKey {
        case textKk = "text_kk"
        case translationRu = "translation_ru"
    }
}

// MARK: - AnswerResult

/// Ответ сервера на POST /progress/submit: верно ли, правильный ответ, подсказка и начисленные жамбы.
struct AnswerResult: Decodable {
    let isCorrect: Bool
    let correctAnswer: String
    let explanation: String
    let jamby: JambyBlock

    enum CodingKeys: String, CodingKey {
        case explanation, jamby
        case isCorrect = "is_correct"
        case correctAnswer = "correct_answer"
    }
}

struct JambyBlock: Decodable {
    struct Event: Decodable {
        let amount: Int
    }

    let earned: [Event]
    let balance: Int

    /// Сколько жамбы принёс этот ответ (за ответ, за звезду, за цель дня — всё вместе).
    var earnedTotal: Int {
        earned.reduce(0) { $0 + $1.amount }
    }
}
