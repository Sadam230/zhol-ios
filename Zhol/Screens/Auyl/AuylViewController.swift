import UIKit

// MARK: - AuylViewController

/// Вкладка «Ауыл»: ученик тратит жамбы, заработанные на уроках, на постройки своего ауыла.
final class AuylViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var headerImageView: UIImageView!
    @IBOutlet private weak var balanceLabel: UILabel!
    @IBOutlet private weak var auylLevelLabel: UILabel!
    @IBOutlet private weak var streakLabel: UILabel!
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - Properties

    private let service = AuylService()
    private let tokenStore = TokenStore()
    private var state: AuylState?

    private var buildings: [Building] {
        state?.buildings ?? []
    }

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
        headerImageView.image = UIImage(named: "auyl_bg")
        balanceLabel.font = ZholFont.font(.bold, size: 22, style: .title2)
        balanceLabel.layer.cornerRadius = 16
        balanceLabel.layer.masksToBounds = true
    }

    /// Жамбы зарабатываются на карте, поэтому ауыл обновляем при каждом открытии вкладки.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadState(showSpinner: state == nil)
    }

    // MARK: - Loading

    private func loadState(showSpinner: Bool) {
        guard tokenStore.isLoggedIn else {
            status.show(.failed(message: APIError.unauthorized.userMessage))
            return
        }
        if showSpinner {
            status.show(.loading)
        }
        service.fetchState { [weak self] result in
            self?.handle(result)
        }
    }

    /// Один обработчик для загрузки и для покупки: оба запроса возвращают новое состояние ауыла.
    private func handle(_ result: Result<AuylState, APIError>) {
        switch result {
        case .success(let state):
            self.state = state
            render(state)
        case .failure(.unauthorized):
            status.show(.failed(message: APIError.unauthorized.userMessage))
            presentLogin(delegate: self)
        case .failure(let error):
            if state == nil {
                status.show(.failed(message: error.userMessage))
            } else {
                showAlert(title: "Не получилось", message: error.userMessage)
            }
        }
    }

    private func render(_ state: AuylState) {
        balanceLabel.text = "  🪙 \(state.balance) жамбы  "
        auylLevelLabel.text = "Ауыл деңгейі: \(state.level) / \(state.maxLevel)"
        streakLabel.text = state.streakDays > 0 ? "🔥 Серия: \(state.streakDays) дн." : "Пройдите урок сегодня, чтобы начать серию"
        collectionView.reloadData()
        status.show(.loaded)
    }

    // MARK: - Building

    private func confirmBuild(_ building: Building) {
        switch building.state {
        case .locked(let levelsLeft):
            showAlert(title: building.titleRu, message: "Откроется на уровне \(building.section). Осталось пройти уровней: \(levelsLeft).")
        case .maxed:
            showAlert(title: building.titleRu, message: "Уже максимальный уровень.")
        case .tooExpensive(let price):
            let need = price - (state?.balance ?? 0)
            showAlert(title: building.titleRu, message: "Нужно \(price) жамбы, не хватает \(need). Проходите уроки!")
        case .canBuy(let price):
            let action = building.isBuilt ? "Улучшить до уровня \(building.nextLevel)" : "Построить"
            let alert = UIAlertController(title: building.titleKk, message: "\(action) за \(price) жамбы?", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
            alert.addAction(UIAlertAction(title: action, style: .default) { [weak self] _ in
                self?.build(building)
            })
            present(alert, animated: true)
        }
    }

    private func build(_ building: Building) {
        service.build(building) { [weak self] result in
            self?.handle(result)
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Понятно", style: .default))
        present(alert, animated: true)
    }

    // MARK: - Actions

    @IBAction private func retryTapped(_ sender: UIButton) {
        if tokenStore.isLoggedIn {
            loadState(showSpinner: true)
        } else {
            presentLogin(delegate: self)
        }
    }
}

// MARK: - UICollectionViewDataSource

extension AuylViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        buildings.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        // as! допустим: это наша ячейка, зарегистрированная в Storyboard под этим идентификатором.
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: BuildingCell.reuseIdentifier, for: indexPath) as! BuildingCell
        cell.configure(with: buildings[indexPath.item])
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension AuylViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        confirmBuild(buildings[indexPath.item])
    }
}

// MARK: - LoginViewControllerDelegate

extension AuylViewController: LoginViewControllerDelegate {

    func loginViewControllerDidLogIn(_ controller: LoginViewController) {
        loadState(showSpinner: true)
    }
}
