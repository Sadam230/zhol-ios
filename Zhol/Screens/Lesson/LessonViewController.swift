import UIKit

// MARK: - LessonViewControllerDelegate

/// Свой протокол-делегат: урок сообщает карте, что он пройден, и карта обновляет звёзды и замки.
protocol LessonViewControllerDelegate: AnyObject {
    func lessonViewController(_ controller: LessonViewController, didFinish outcome: LessonOutcome)
}

// MARK: - LessonViewController

/// Урок: задания по очереди. После ответа сервер проверяет его, а экран показывает
/// подсказку, почему так правильно, и реакцию Боты.
final class LessonViewController: UIViewController {

    private enum Segue: String {
        case showResult
    }

    // MARK: - Outlets

    @IBOutlet private weak var progressView: UIProgressView!
    @IBOutlet private weak var scrollView: UIScrollView!
    @IBOutlet private weak var sceneImageView: UIImageView!
    @IBOutlet private weak var botaImageView: UIImageView!
    @IBOutlet private weak var promptLabel: UILabel!
    @IBOutlet private weak var promptRuLabel: UILabel!
    @IBOutlet private weak var passageCardView: UIView!
    @IBOutlet private weak var passageLabel: UILabel!
    @IBOutlet private weak var answerLabel: UILabel!
    @IBOutlet private var optionButtons: [UIButton]!
    @IBOutlet private weak var resetButton: UIButton!
    @IBOutlet private weak var bottomStackView: UIStackView!
    @IBOutlet private weak var feedbackCardView: UIView!
    @IBOutlet private weak var feedbackTitleLabel: UILabel!
    @IBOutlet private weak var feedbackAnswerLabel: UILabel!
    @IBOutlet private weak var feedbackExplanationLabel: UILabel!
    @IBOutlet private weak var actionButton: UIButton!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - Properties

    weak var delegate: LessonViewControllerDelegate?

    private let service = LearningService()
    private var level: Level?
    private var zone = SceneZone.desert
    private var session = LessonSession(exercises: [])
    private var phase = LessonPhase.answering

    /// Ответ ученика: выбранный вариант (choice, reading) или собранные слова (build) — по индексам кнопок.
    private var selectedIndex: Int?
    private var builtIndices: [Int] = []
    private var startedAt = Date()

    private lazy var status = StatusPresenter(
        contentView: scrollView,
        spinner: spinner,
        messageView: messageStackView,
        messageLabel: messageLabel,
        retryButton: retryButton
    )

    // MARK: - Configuration

    /// Вызывается картой до показа экрана (данные вперёд).
    func configure(level: Level, zone: SceneZone) {
        self.level = level
        self.zone = zone
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = level?.title
        sceneImageView.image = zone.image
        botaImageView.image = BotaPose.think.image
        promptLabel.font = ZholFont.font(.semibold, size: 20, style: .title3)
        passageCardView.applyCardStyle(cornerRadius: 14)
        feedbackCardView.layer.cornerRadius = 16
        loadExercises()
    }

    // MARK: - Loading

    private func loadExercises() {
        guard let level else { return }
        status.show(.loading)
        bottomStackView.isHidden = true
        service.fetchExercises(levelID: level.id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let exercises) where exercises.isEmpty:
                self.status.show(.empty(message: "В этом уроке пока нет заданий для iOS-версии."))
            case .success(let exercises):
                self.session = LessonSession(exercises: exercises)
                self.status.show(.loaded)
                self.bottomStackView.isHidden = false
                self.showCurrentExercise()
            case .failure(let error):
                self.status.show(.failed(message: error.userMessage))
            }
        }
    }

    // MARK: - Exercise

    private func showCurrentExercise() {
        guard let exercise = session.current else { return }
        phase = .answering
        selectedIndex = nil
        builtIndices = []
        startedAt = Date()

        progressView.setProgress(session.progress, animated: true)
        botaImageView.image = BotaPose.think.image
        promptLabel.text = exercise.type == .build ? "Сөйлем құраңыз: \(exercise.prompt)" : exercise.prompt
        promptRuLabel.text = exercise.promptRu
        promptRuLabel.isHidden = exercise.promptRu == nil
        passageLabel.text = exercise.passage?.textKk
        passageCardView.isHidden = exercise.passage == nil
        answerLabel.isHidden = exercise.type != .build
        resetButton.isHidden = exercise.type != .build
        feedbackCardView.isHidden = true

        for (index, button) in optionButtons.enumerated() {
            button.isHidden = index >= exercise.options.count
        }
        refreshAnswer()
        scrollView.setContentOffset(.zero, animated: false)
    }

    /// Перерисовывает варианты, собранную фразу и кнопку «Тексеру» по текущему ответу.
    private func refreshAnswer() {
        guard let exercise = session.current else { return }
        for (index, button) in optionButtons.enumerated() where index < exercise.options.count {
            let style: OptionStyle
            if exercise.type == .build {
                style = builtIndices.contains(index) ? .used : .normal
            } else {
                style = selectedIndex == index ? .selected : .normal
            }
            button.applyOptionStyle(style, title: exercise.options[index])
        }
        answerLabel.text = builtIndices.isEmpty ? "Сөздерді басыңыз…" : answerText(for: exercise)
        setActionButton(title: "Тексеру", enabled: !answerText(for: exercise).isEmpty)
    }

    private func answerText(for exercise: Exercise) -> String {
        switch exercise.type {
        case .build:
            return builtIndices.map { exercise.options[$0] }.joined(separator: " ")
        case .choice, .reading, .listen:
            return selectedIndex.map { exercise.options[$0] } ?? ""
        }
    }

    // MARK: - Checking

    private func submitAnswer() {
        guard let exercise = session.current else { return }
        phase = .checking
        actionButton.configuration?.showsActivityIndicator = true

        let body = SubmitAnswerBody(
            exerciseID: exercise.id,
            answer: answerText(for: exercise),
            responseMs: Int(Date().timeIntervalSince(startedAt) * 1000)
        )
        service.submit(body) { [weak self] result in
            guard let self else { return }
            self.actionButton.configuration?.showsActivityIndicator = false
            switch result {
            case .success(let answer):
                self.session.record(answer)
                self.showFeedback(answer, for: exercise)
            case .failure(let error):
                // Ответ не дошёл — даём попробовать ещё раз, ответ ученика не теряется.
                self.phase = .answering
                self.showFeedbackCard(title: "Не удалось проверить", answer: nil, explanation: error.userMessage, isCorrect: false)
                self.setActionButton(title: "Тексеру", enabled: true)
            }
        }
    }

    private func showFeedback(_ result: AnswerResult, for exercise: Exercise) {
        phase = .feedback
        botaImageView.image = result.isCorrect ? BotaPose.joy.image : BotaPose.support.image

        // В заданиях с вариантами подсвечиваем верный зелёным, а ошибочный выбор — красным.
        if exercise.type != .build {
            for (index, button) in optionButtons.enumerated() where index < exercise.options.count {
                let option = exercise.options[index]
                if option == result.correctAnswer {
                    button.applyOptionStyle(.correct, title: option)
                } else if index == selectedIndex {
                    button.applyOptionStyle(.wrong, title: option)
                }
            }
        }

        let earned = result.jamby.earnedTotal
        let title = result.isCorrect ? (earned > 0 ? "Дұрыс! +\(earned) жамбы" : "Дұрыс!") : "Қате"
        showFeedbackCard(
            title: title,
            answer: result.isCorrect ? nil : "Дұрыс жауабы: \(result.correctAnswer)",
            explanation: result.explanation,
            isCorrect: result.isCorrect
        )
        setActionButton(title: session.isLast ? "Нәтиже" : "Келесі", enabled: true)
    }

    private func showFeedbackCard(title: String, answer: String?, explanation: String, isCorrect: Bool) {
        feedbackCardView.backgroundColor = isCorrect ? ZholColor.okSoft : ZholColor.errSoft
        feedbackTitleLabel.textColor = isCorrect ? ZholColor.ok : ZholColor.err
        feedbackTitleLabel.text = title
        feedbackAnswerLabel.text = answer
        feedbackAnswerLabel.isHidden = answer == nil
        feedbackExplanationLabel.text = explanation
        feedbackExplanationLabel.isHidden = explanation.isEmpty
        feedbackCardView.isHidden = false
    }

    private func setActionButton(title: String, enabled: Bool) {
        actionButton.configuration?.title = title
        actionButton.isEnabled = enabled
    }

    private func goNext() {
        session.advance()
        if session.current == nil {
            progressView.setProgress(1, animated: true)
            performSegue(withIdentifier: Segue.showResult.rawValue, sender: nil)
        } else {
            showCurrentExercise()
        }
    }

    // MARK: - Actions

    @IBAction private func optionTapped(_ sender: UIButton) {
        guard phase == .answering, let index = optionButtons.firstIndex(of: sender), let exercise = session.current else { return }
        if exercise.type == .build {
            if !builtIndices.contains(index) {
                builtIndices.append(index)
            }
        } else {
            selectedIndex = index
        }
        refreshAnswer()
    }

    @IBAction private func resetTapped(_ sender: UIButton) {
        guard phase == .answering else { return }
        builtIndices = []
        refreshAnswer()
    }

    @IBAction private func actionTapped(_ sender: UIButton) {
        switch phase {
        case .answering: submitAnswer()
        case .checking: break
        case .feedback: goNext()
        }
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadExercises()
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard
            Segue(rawValue: segue.identifier ?? "") == .showResult,
            let result = segue.destination as? LessonResultViewController
        else { return }
        let outcome = session.outcome
        result.configure(outcome: outcome)
        // Экран результата закрылся — сообщаем карте и возвращаемся на неё.
        result.onClose = { [weak self] in
            guard let self else { return }
            self.delegate?.lessonViewController(self, didFinish: outcome)
            self.navigationController?.popViewController(animated: true)
        }
    }
}
