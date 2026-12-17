import UIKit

// MARK: - TopicTextBuilder

/// Собирает текст темы (правило, таблица, примеры, совет) в один NSAttributedString
/// для UITextView. Отдельный тип, чтобы контроллер не разрастался.
enum TopicTextBuilder {

    private enum Style {
        case heading
        case body
        case secondary
        case example

        var font: UIFont {
            switch self {
            case .heading:
                return UIFont.preferredFont(forTextStyle: .headline)
            case .body:
                return UIFont.preferredFont(forTextStyle: .body)
            case .secondary:
                return UIFont.preferredFont(forTextStyle: .subheadline)
            case .example:
                return UIFont.preferredFont(forTextStyle: .callout)
            }
        }

        var color: UIColor {
            switch self {
            case .heading, .body, .example:
                return .label
            case .secondary:
                return .secondaryLabel
            }
        }
    }

    static func makeText(for topic: GrammarTopic) -> NSAttributedString {
        let text = NSMutableAttributedString()

        append(topic.summary, style: .heading, to: text)
        for paragraph in topic.body {
            append(paragraph, style: .body, to: text)
        }

        if let table = topic.table, !table.rows.isEmpty {
            append("Таблица окончаний", style: .heading, to: text)
            for row in table.rows {
                append(describe(row: row, headers: table.headers), style: .secondary, to: text)
            }
        }

        if !topic.examples.isEmpty {
            append("Примеры", style: .heading, to: text)
            for example in topic.examples {
                append("\(example.kk)\n— \(example.ru)", style: .example, to: text)
            }
        }

        if let tip = topic.cleanTip {
            append("Совет", style: .heading, to: text)
            append(tip, style: .body, to: text)
        }

        if !topic.levels.isEmpty {
            append("Где тренируется в «Жол»", style: .heading, to: text)
            let lessons = topic.levels
                .sorted { $0.order < $1.order }
                .map { "• \($0.title)" }
                .joined(separator: "\n")
            append(lessons, style: .secondary, to: text)
        }

        return text
    }

    // MARK: - Private

    /// Строка таблицы как текст: «Заголовок: значение» на каждую колонку.
    private static func describe(row: [String], headers: [String]) -> String {
        row.enumerated()
            .map { index, value in
                let header = index < headers.count ? headers[index] : ""
                return header.isEmpty ? value : "\(header): \(value)"
            }
            .joined(separator: "\n")
    }

    private static func append(_ string: String, style: Style, to text: NSMutableAttributedString) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.paragraphSpacing = style == .heading ? 4 : 10
        paragraph.paragraphSpacingBefore = style == .heading && text.length > 0 ? 12 : 0

        let attributes: [NSAttributedString.Key: Any] = [
            .font: style.font,
            .foregroundColor: style.color,
            .paragraphStyle: paragraph
        ]
        let prefix = text.length > 0 ? "\n" : ""
        text.append(NSAttributedString(string: prefix + string, attributes: attributes))
    }
}
