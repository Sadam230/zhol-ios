import Foundation

// MARK: - HTTPMethod

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
}

// MARK: - Endpoint

/// Описание одного запроса: куда, каким методом, с каким телом и нужен ли токен.
/// Протокол реализуют четыре типа: GrammarEndpoint, AlphabetEndpoint, ZholEndpoint и FirebaseEndpoint.
protocol Endpoint {
    var baseURL: URL? { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var queryItems: [URLQueryItem] { get }
    var body: (any Encodable)? { get }
    var requiresAuth: Bool { get }
}

extension Endpoint {
    // Значения по умолчанию: GET на сервер «Жол», без тела и без токена.
    var baseURL: URL? { URL(string: APIConfig.baseURLString) }
    var method: HTTPMethod { .get }
    var queryItems: [URLQueryItem] { [] }
    var body: (any Encodable)? { nil }
    var requiresAuth: Bool { false }

    /// Полный URL. Логика сборки адреса одна для всех запросов, поэтому живёт в расширении протокола.
    var url: URL? {
        guard let baseURL else { return nil }
        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)
        components?.queryItems = queryItems.isEmpty ? nil : queryItems
        return components?.url
    }
}

// MARK: - GrammarEndpoint (публичные)

enum GrammarEndpoint: Endpoint {
    case index
    case topic(id: String)

    var path: String {
        switch self {
        case .index: return "grammar"
        case .topic(let id): return "grammar/\(id)"
        }
    }
}

// MARK: - AlphabetEndpoint (публичный)

enum AlphabetEndpoint: Endpoint {
    case letters

    var path: String { "alphabet" }
}

// MARK: - ZholEndpoint (нужен вход)

enum ZholEndpoint: Endpoint {
    case login(idToken: String)
    case me
    case jamby
    case levels
    case exercises(levelID: Int)
    case submit(SubmitAnswerBody)
    case auyl
    case build(kind: String, level: Int)

    var path: String {
        switch self {
        case .login: return "auth/firebase"
        case .me: return "users/me"
        case .jamby: return "users/me/jamby"
        case .levels: return "levels/progress"
        case .exercises(let levelID): return "levels/\(levelID)/exercises"
        case .submit: return "progress/submit"
        case .auyl: return "auyl"
        case .build: return "auyl/build"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .login, .submit, .build: return .post
        case .me, .jamby, .levels, .exercises, .auyl: return .get
        }
    }

    var body: (any Encodable)? {
        switch self {
        case .login(let idToken): return LoginBody(idToken: idToken)
        case .submit(let answer): return answer
        case .build(let kind, let level): return BuildBody(kind: kind, level: level)
        case .me, .jamby, .levels, .exercises, .auyl: return nil
        }
    }

    /// Вход сам выдаёт токен, поэтому токен ему не нужен. Остальным — нужен.
    var requiresAuth: Bool {
        switch self {
        case .login: return false
        default: return true
        }
    }
}

// MARK: - FirebaseEndpoint

/// Вход по почте и паролю через REST API Firebase — как в дипломной версии, без Firebase SDK.
enum FirebaseEndpoint: Endpoint {
    case signIn(email: String, password: String)

    var baseURL: URL? { URL(string: "https://identitytoolkit.googleapis.com/v1") }
    var path: String { "accounts:signInWithPassword" }
    var method: HTTPMethod { .post }
    /// Ключ берётся из Info.plist, а туда — из Secrets.xcconfig, которого нет в репозитории.
    var queryItems: [URLQueryItem] { [URLQueryItem(name: "key", value: APIConfig.firebaseAPIKey ?? "")] }

    var body: (any Encodable)? {
        switch self {
        case .signIn(let email, let password):
            return FirebaseSignInBody(email: email, password: password)
        }
    }
}
