import Foundation

// MARK: - GrammarTopic

/// Полная тема из ответа GET /grammar/{id}: правило, таблица окончаний, примеры, совет.
struct GrammarTopic: Decodable {
    let id: String
    let titleKk: String
    let titleRu: String
    let cefr: CEFRLevel
    let summary: String
    let body: [String]
    let table: GrammarTable?
    let examples: [GrammarExample]
    let tip: String?
    let section: SectionInfo
    let levels: [LessonInfo]

    enum CodingKeys: String, CodingKey {
        case id, cefr, summary, body, table, examples, tip, section, levels
        case titleKk = "title_kk"
        case titleRu = "title_ru"
    }

    /// Совет без пустых строк: у части тем сервер присылает "" или null.
    var cleanTip: String? {
        guard let tip, !tip.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        return tip
    }
}

// MARK: - Nested models

struct GrammarTable: Decodable {
    let headers: [String]
    let rows: [[String]]
}

struct GrammarExample: Decodable {
    let kk: String
    let ru: String
}

struct SectionInfo: Decodable {
    let code: String
    let titleRu: String

    enum CodingKeys: String, CodingKey {
        case code
        case titleRu = "title_ru"
    }
}

/// Урок курса «Жол», где тренируется тема.
struct LessonInfo: Decodable {
    let id: Int
    let order: Int
    let title: String
}
