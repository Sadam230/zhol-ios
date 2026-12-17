import Foundation

// MARK: - GrammarFilter

/// Настройки фильтра. Экран фильтра получает копию, меняет её и отдаёт обратно через делегат.
/// Структура (значение), поэтому изменения на экране фильтра не затрагивают список,
/// пока пользователь не нажал «Применить».
struct GrammarFilter: Equatable {
    /// nil — показывать все уровни.
    var level: CEFRLevel?
    var onlyNotLearned = false

    /// Включён ли хоть один фильтр — для подписи кнопки на экране списка.
    var isActive: Bool {
        level != nil || onlyNotLearned
    }

    func allows(_ topic: GrammarTopicSummary, isLearned: Bool) -> Bool {
        if let level, topic.cefr != level {
            return false
        }
        if onlyNotLearned && isLearned {
            return false
        }
        return true
    }
}
