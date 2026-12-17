import Foundation

// MARK: - Request bodies

/// Тела POST-запросов. Encodable + CodingKeys: в Swift camelCase, на сервере snake_case.

struct LoginBody: Encodable {
    let idToken: String

    enum CodingKeys: String, CodingKey {
        case idToken = "id_token"
    }
}

struct SubmitAnswerBody: Encodable {
    let exerciseID: Int
    let answer: String
    /// Сколько миллисекунд ученик думал над ответом — сервер учитывает это в модели знаний.
    let responseMs: Int

    enum CodingKeys: String, CodingKey {
        case answer
        case exerciseID = "exercise_id"
        case responseMs = "response_ms"
    }
}

struct BuildBody: Encodable {
    let kind: String
    let level: Int
}

struct FirebaseSignInBody: Encodable {
    let email: String
    let password: String
    let returnSecureToken = true
}
