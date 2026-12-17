import Foundation

// MARK: - APIConfig

enum APIConfig {
    /// Сервер приложения «Жол» (Django REST Framework).
    static let baseURLString = "https://kazakh-ai-tutor.onrender.com"
    /// Бесплатный сервер просыпается до минуты, поэтому таймаут больше обычного.
    static let timeout: TimeInterval = 90

    /// Ключ Firebase не хранится в коде: Secrets.xcconfig → Info.plist → сюда.
    static var firebaseAPIKey: String? {
        guard
            let key = Bundle.main.object(forInfoDictionaryKey: "FirebaseAPIKey") as? String,
            !key.isEmpty
        else { return nil }
        return key
    }
}

// MARK: - APIClient

/// Единственное место, где приложение ходит в сеть. Контроллеры о URLSession не знают.
/// Структура: своего изменяемого состояния у клиента нет (токен лежит в Keychain).
struct APIClient {
    static let shared = APIClient()

    private let session: URLSession
    private let tokenStore: TokenStore

    init(session: URLSession = APIClient.makeSession(), tokenStore: TokenStore = TokenStore()) {
        self.session = session
        self.tokenStore = tokenStore
    }

    static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = APIConfig.timeout
        return URLSession(configuration: configuration)
    }

    // MARK: - Requests

    /// Отправляет запрос и декодирует ответ в тип T.
    /// completion всегда вызывается на главном потоке, поэтому в нём можно сразу менять интерфейс.
    func send<T: Decodable>(
        _ endpoint: any Endpoint,
        as type: T.Type,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        let request: URLRequest
        switch makeRequest(for: endpoint) {
        case .success(let built):
            request = built
        case .failure(let error):
            completion(.failure(error))
            return
        }

        let task = session.dataTask(with: request) { data, response, error in
            let result: Result<T, APIError> = APIClient.makeResult(data: data, response: response, error: error)
            DispatchQueue.main.async {
                completion(result)
            }
        }
        task.resume()
    }

    // MARK: - Private

    private func makeRequest(for endpoint: any Endpoint) -> Result<URLRequest, APIError> {
        guard let url = endpoint.url else {
            return .failure(.invalidURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let body = endpoint.body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try? JSONEncoder().encode(body)
        }
        if endpoint.requiresAuth {
            guard let token = tokenStore.token else {
                return .failure(.unauthorized)
            }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return .success(request)
    }

    private static func makeResult<T: Decodable>(
        data: Data?,
        response: URLResponse?,
        error: Error?
    ) -> Result<T, APIError> {
        if let error {
            return .failure(APIError(urlError: error))
        }
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            if http.statusCode == 401 {
                return .failure(.unauthorized)
            }
            let code = data.flatMap { try? JSONDecoder().decode(ServerErrorBody.self, from: $0) }?.bestCode
            return .failure(.server(statusCode: http.statusCode, code: code))
        }
        guard let data, !data.isEmpty else {
            return .failure(.emptyResponse)
        }
        do {
            return .success(try JSONDecoder().decode(T.self, from: data))
        } catch {
            return .failure(.decoding)
        }
    }
}
