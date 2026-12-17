import Foundation

// MARK: - LessonPhase

/// Этап работы с одним заданием. Кнопка внизу экрана делает разное в зависимости от этапа.
enum LessonPhase {
    /// Ученик выбирает ответ, кнопка «Тексеру» (проверить).
    case answering
    /// Ответ отправлен, ждём сервер.
    case checking
    /// Показана подсказка, кнопка «Келесі» (дальше).
    case feedback
}

// MARK: - LessonSession

/// Логика урока без UIKit: какое задание сейчас, сколько верных, сколько жамбы.
/// Структура: копия урока никому не нужна, а менять её можно только через mutating-методы.
struct LessonSession {
    let exercises: [Exercise]
    private(set) var index = 0
    private(set) var correctCount = 0
    private(set) var jambyEarned = 0

    init(exercises: [Exercise]) {
        self.exercises = exercises
    }

    var current: Exercise? {
        exercises.indices.contains(index) ? exercises[index] : nil
    }

    var isLast: Bool {
        index == exercises.count - 1
    }

    /// Для UIProgressView: 0…1.
    var progress: Float {
        exercises.isEmpty ? 0 : Float(index) / Float(exercises.count)
    }

    mutating func record(_ result: AnswerResult) {
        if result.isCorrect {
            correctCount += 1
        }
        jambyEarned += result.jamby.earnedTotal
    }

    mutating func advance() {
        index += 1
    }

    var outcome: LessonOutcome {
        LessonOutcome(correct: correctCount, total: exercises.count, jambyEarned: jambyEarned)
    }
}

// MARK: - LessonOutcome

/// Итог урока — уходит на экран результата и назад на карту.
struct LessonOutcome {
    let correct: Int
    let total: Int
    let jambyEarned: Int

    var ratio: Double {
        total == 0 ? 0 : Double(correct) / Double(total)
    }

    /// Пороги звёзд как на сервере «Жол»: 90% — три, 75% — две, 50% — одна.
    var stars: Int {
        switch ratio {
        case 0.9...: return 3
        case 0.75..<0.9: return 2
        case 0.5..<0.75: return 1
        default: return 0
        }
    }

    /// Ниже 50% уровень не пройден и следующий не откроется.
    var isPassed: Bool {
        ratio >= 0.5
    }
}
