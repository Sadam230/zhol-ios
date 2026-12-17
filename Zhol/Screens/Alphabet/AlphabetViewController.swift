import UIKit

// MARK: - AlphabetViewController

/// Вкладка «Алфавит»: 42 буквы казахского алфавита в UICollectionView.
/// Цвет показывает класс по сингармонизму, звёздочка — буквы, которых нет в русском.
final class AlphabetViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var legendLabel: UILabel!
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - Properties

    private let service = AlphabetService()
    private var letters: [Letter] = []

    private lazy var status = StatusPresenter(
        contentView: collectionView,
        spinner: spinner,
        messageView: messageStackView,
        messageLabel: messageLabel,
        retryButton: retryButton
    )

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.dataSource = self
        collectionView.delegate = self
        // Размер ячейки фиксированный (задан в Storyboard), без автоподбора.
        (collectionView.collectionViewLayout as? UICollectionViewFlowLayout)?.estimatedItemSize = .zero
        legendLabel.text = "Красные — твёрдые, синие — мягкие, серые — нейтральные. ★ — только в казахском."
        loadLetters()
    }

    // MARK: - Loading

    private func loadLetters() {
        status.show(.loading)
        service.fetchLetters { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let letters):
                self.letters = letters.sorted { $0.position < $1.position }
                self.updateLegend()
                self.collectionView.reloadData()
                self.status.show(letters.isEmpty ? .empty(message: "Алфавит пуст.") : .loaded)
            case .failure(let error):
                self.status.show(.failed(message: error.userMessage))
            }
        }
    }

    /// Счётчики по видам букв: словарь «вид → количество».
    private func updateLegend() {
        let counts: [LetterKind: Int] = Dictionary(grouping: letters, by: { $0.kind }).mapValues { $0.count }
        let specificCount = letters.filter { $0.isKazakhSpecific }.count
        let summary = "Гласных: \(counts[.vowel] ?? 0) · согласных: \(counts[.consonant] ?? 0)"
            + " · знаков: \(counts[.sign] ?? 0) · только в казахском: \(specificCount)"
        legendLabel.text = "\(summary)\nКрасные — твёрдые, синие — мягкие, серые — нейтральные."
    }

    private func showDetails(for letter: Letter) {
        var lines = [letter.kind.title, letter.harmonyClass.title]
        if letter.isKazakhSpecific {
            lines.append("Есть только в казахском алфавите.")
        }
        if let note = letter.note, !note.isEmpty {
            lines.append(note)
        }
        let alert = UIAlertController(
            title: "\(letter.upper) \(letter.lower)",
            message: lines.joined(separator: "\n"),
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Понятно", style: .default))
        present(alert, animated: true)
    }

    // MARK: - Actions

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadLetters()
    }
}

// MARK: - UICollectionViewDataSource

extension AlphabetViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        letters.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        // as! допустим: это наша ячейка, зарегистрированная в Storyboard под этим идентификатором.
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: LetterCell.reuseIdentifier,
            for: indexPath
        ) as! LetterCell
        cell.configure(with: letters[indexPath.item])
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension AlphabetViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        showDetails(for: letters[indexPath.item])
    }
}
