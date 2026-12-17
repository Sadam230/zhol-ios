import Foundation

// MARK: - LearnedTopicsStore

/// Какие темы пользователь отметил как изученные. Хранится в UserDefaults, поэтому переживает перезапуск.
struct LearnedTopicsStore {
    private let defaults: UserDefaults
    private let key = "learnedTopicIDs"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    private var learnedIDs: Set<String> {
        Set(defaults.stringArray(forKey: key) ?? [])
    }

    func isLearned(_ topicID: String) -> Bool {
        learnedIDs.contains(topicID)
    }

    func setLearned(_ isLearned: Bool, topicID: String) {
        var ids = learnedIDs
        if isLearned {
            ids.insert(topicID)
        } else {
            ids.remove(topicID)
        }
        defaults.set(Array(ids), forKey: key)
    }
}
