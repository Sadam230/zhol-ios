import Foundation
import KeychainAccess

// MARK: - TokenStore

/// Токен сессии «Жол» (JWT на 30 дней). Хранится в Keychain, а не в UserDefaults:
/// Keychain шифрует данные, а токен даёт доступ к аккаунту ученика.
struct TokenStore {
    private let keychain = Keychain(service: "kz.zhol.final.ios")
    private let key = "accessToken"

    var token: String? {
        try? keychain.get(key)
    }

    var isLoggedIn: Bool {
        token != nil
    }

    func save(_ token: String) {
        try? keychain.set(token, key: key)
    }

    func clear() {
        try? keychain.remove(key)
    }
}
