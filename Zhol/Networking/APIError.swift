import Foundation

// MARK: - APIError

enum APIError: Error {
    case invalidURL
    case noConnection
    case timeout
    /// Нет токена или он истёк — нужно войти заново.
    case unauthorized
    /// Сервер ответил ошибкой. code — машинный код из ответа («not_enough», «INVALID_LOGIN_CREDENTIALS»…).
    case server(statusCode: Int, code: String?)
    case emptyResponse
    case decoding

    var userMessage: String {
        switch self {
        case .invalidURL:
            return "Неверный адрес сервера."
        case .noConnection:
            return "Нет подключения к интернету. Проверьте сеть и попробуйте ещё раз."
        case .timeout:
            return "Сервер долго не отвечает. Бесплатный сервер «засыпает» — подождите минуту и нажмите «Повторить»."
        case .unauthorized:
            return "Нужно войти в аккаунт «Жол»."
        case .server(let statusCode, let code):
            return Self.message(forCode: code) ?? "Сервер ответил ошибкой \(statusCode). Попробуйте позже."
        case .emptyResponse:
            return "Сервер прислал пустой ответ."
        case .decoding:
            return "Не удалось прочитать ответ сервера."
        }
    }

    /// Понятный текст для известных кодов ошибок Firebase и сервера «Жол».
    private static func message(forCode code: String?) -> String? {
        switch code {
        case "INVALID_LOGIN_CREDENTIALS"?, "INVALID_PASSWORD"?, "EMAIL_NOT_FOUND"?, "USER_DISABLED"?:
            return "Неверная почта или пароль."
        case "INVALID_EMAIL"?, "MISSING_EMAIL"?:
            return "Проверьте адрес почты."
        case "MISSING_PASSWORD"?:
            return "Введите пароль."
        case "TOO_MANY_ATTEMPTS_TRY_LATER"?:
            return "Слишком много попыток. Подождите несколько минут."
        case "API_KEY_INVALID"?:
            return "Нет ключа Firebase. Создайте файл Secrets.xcconfig (см. README)."
        case "not_enough"?:
            return "Не хватает жамбы. Проходите уроки, чтобы заработать ещё."
        case "locked"?:
            return "Эта постройка откроется на уровне A2."
        case "max_level"?:
            return "Постройка уже максимального уровня."
        case "no_space"?:
            return "В ауле нет свободного места."
        case "Level is locked"?:
            return "Этот уровень ещё закрыт."
        default:
            return nil
        }
    }

    /// Переводит системную ошибку URLSession в понятный случай.
    init(urlError: Error) {
        switch (urlError as? URLError)?.code {
        case .timedOut?:
            self = .timeout
        default:
            self = .noConnection
        }
    }
}

// MARK: - ServerErrorBody

/// Тело ответа с ошибкой. У сервера «Жол»: {"detail": "...", "code": "..."};
/// у Firebase: {"error": {"message": "INVALID_LOGIN_CREDENTIALS"}}.
struct ServerErrorBody: Decodable {
    struct FirebaseError: Decodable {
        let message: String?
    }

    let detail: String?
    let code: String?
    let error: FirebaseError?

    /// Самый точный код из того, что прислали. У Firebase после кода бывает пояснение через « : ».
    var bestCode: String? {
        if let message = error?.message {
            return message.components(separatedBy: " ").first
        }
        return code ?? detail
    }
}
