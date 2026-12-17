import Foundation

// MARK: - GrammarSection

/// Раздел справочника грамматики из ответа GET /grammar.
/// Структура: это просто данные без своей «личности», их удобно копировать.
struct GrammarSection: Decodable {
    let code: String
    let titleKk: String
    let titleRu: String
    let aboutRu: String
    let topics: [GrammarTopicSummary]

    // Имена в JSON в стиле snake_case, а в Swift — camelCase.
    enum CodingKeys: String, CodingKey {
        case code, topics
        case titleKk = "title_kk"
        case titleRu = "title_ru"
        case aboutRu = "about_ru"
    }
}

// MARK: - GrammarTopicSummary

/// Краткая карточка темы для строки списка.
struct GrammarTopicSummary: Decodable {
    let id: String
    let titleKk: String
    let titleRu: String
    let cefr: CEFRLevel
    let summary: String

    enum CodingKeys: String, CodingKey {
        case id, cefr, summary
        case titleKk = "title_kk"
        case titleRu = "title_ru"
    }

    /// Подходит ли тема под поисковый запрос (по-казахски или по-русски).
    func matches(query: String) -> Bool {
        guard !query.isEmpty else { return true }
        return titleKk.lowercased().contains(query) || titleRu.lowercased().contains(query)
    }
}
