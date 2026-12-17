import UIKit

// MARK: - StatusPresenter

/// Показывает загрузку, ошибку или пустой результат. Его используют все три экрана с сетью,
/// поэтому логика «что спрятать, что показать» написана один раз.
/// Сами вьюшки сделаны в Storyboard, здесь только ссылки на них.
struct StatusPresenter {
    let contentView: UIView
    let spinner: UIActivityIndicatorView
    let messageView: UIView
    let messageLabel: UILabel
    let retryButton: UIButton

    func show(_ state: ScreenState) {
        switch state {
        case .loading:
            spinner.startAnimating()
            contentView.isHidden = true
            messageView.isHidden = true
        case .loaded:
            spinner.stopAnimating()
            contentView.isHidden = false
            messageView.isHidden = true
        case .empty(let message):
            showMessage(message, canRetry: false)
        case .failed(let message):
            showMessage(message, canRetry: true)
        }
    }

    private func showMessage(_ message: String, canRetry: Bool) {
        spinner.stopAnimating()
        contentView.isHidden = true
        messageLabel.text = message
        retryButton.isHidden = !canRetry
        messageView.isHidden = false
    }
}
