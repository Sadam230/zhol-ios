import Foundation

// Сервисы — тонкий слой между экранами и APIClient: экран просит «уровни», а не «GET /levels/progress».
// Все сервисы — структуры: своего состояния у них нет.

// MARK: - AuthService

struct AuthService {
    private let client: APIClient
    private let tokenStore: TokenStore

    init(client: APIClient = .shared, tokenStore: TokenStore = TokenStore()) {
        self.client = client
        self.tokenStore = tokenStore
    }

    /// Вход в два шага, как в дипломной версии:
    /// 1) Firebase проверяет почту и пароль и выдаёт idToken;
    /// 2) сервер «Жол» меняет idToken на свой токен сессии, который мы сохраняем в Keychain.
    func signIn(email: String, password: String, completion: @escaping (Result<Void, APIError>) -> Void) {
        client.send(FirebaseEndpoint.signIn(email: email, password: password), as: FirebaseAuthResponse.self) { result in
            switch result {
            case .success(let firebase):
                exchange(idToken: firebase.idToken, completion: completion)
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func signOut() {
        tokenStore.clear()
    }

    private func exchange(idToken: String, completion: @escaping (Result<Void, APIError>) -> Void) {
        client.send(ZholEndpoint.login(idToken: idToken), as: AuthResult.self) { result in
            switch result {
            case .success(let auth):
                tokenStore.save(auth.accessToken)
                completion(.success(()))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

// MARK: - LearningService

struct LearningService {
    private let client: APIClient

    init(client: APIClient = .shared) {
        self.client = client
    }

    func fetchProfile(completion: @escaping (Result<UserProfile, APIError>) -> Void) {
        client.send(ZholEndpoint.me, as: UserProfile.self, completion: completion)
    }

    func fetchJamby(completion: @escaping (Result<JambySummary, APIError>) -> Void) {
        client.send(ZholEndpoint.jamby, as: JambySummary.self, completion: completion)
    }

    func fetchLevels(completion: @escaping (Result<[Level], APIError>) -> Void) {
        client.send(ZholEndpoint.levels, as: [Level].self, completion: completion)
    }

    /// Задания урока. Диктанты (listen) в iOS-версии не показываем: им нужна озвучка,
    /// а в звёзды и открытие следующего уровня они всё равно не входят.
    func fetchExercises(levelID: Int, completion: @escaping (Result<[Exercise], APIError>) -> Void) {
        client.send(ZholEndpoint.exercises(levelID: levelID), as: [Exercise].self) { result in
            completion(result.map { exercises in exercises.filter { $0.type.isSupported } })
        }
    }

    func submit(_ answer: SubmitAnswerBody, completion: @escaping (Result<AnswerResult, APIError>) -> Void) {
        client.send(ZholEndpoint.submit(answer), as: AnswerResult.self, completion: completion)
    }
}

// MARK: - AuylService

struct AuylService {
    private let client: APIClient

    init(client: APIClient = .shared) {
        self.client = client
    }

    func fetchState(completion: @escaping (Result<AuylState, APIError>) -> Void) {
        client.send(ZholEndpoint.auyl, as: AuylState.self, completion: completion)
    }

    /// Построить или улучшить: сервер сам списывает жамбы и возвращает новое состояние ауыла.
    func build(_ building: Building, completion: @escaping (Result<AuylState, APIError>) -> Void) {
        client.send(ZholEndpoint.build(kind: building.kind, level: building.nextLevel), as: AuylState.self, completion: completion)
    }
}

// MARK: - GrammarService

struct GrammarService {
    private let client: APIClient

    init(client: APIClient = .shared) {
        self.client = client
    }

    func fetchSections(completion: @escaping (Result<[GrammarSection], APIError>) -> Void) {
        client.send(GrammarEndpoint.index, as: [GrammarSection].self, completion: completion)
    }

    func fetchTopic(id: String, completion: @escaping (Result<GrammarTopic, APIError>) -> Void) {
        client.send(GrammarEndpoint.topic(id: id), as: GrammarTopic.self, completion: completion)
    }
}

// MARK: - AlphabetService

struct AlphabetService {
    private let client: APIClient

    init(client: APIClient = .shared) {
        self.client = client
    }

    func fetchLetters(completion: @escaping (Result<[Letter], APIError>) -> Void) {
        client.send(AlphabetEndpoint.letters, as: [Letter].self, completion: completion)
    }
}
