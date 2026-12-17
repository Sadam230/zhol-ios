import UIKit

// MARK: - LoginViewControllerDelegate

/// Свой протокол-делегат: экран входа сообщает, что ученик вошёл, и экран, который его показал, обновляется.
protocol LoginViewControllerDelegate: AnyObject {
    func loginViewControllerDidLogIn(_ controller: LoginViewController)
}

// MARK: - LoginViewController

/// Вход в аккаунт «Жол» по почте и паролю. Показывается модально, закрыть без входа нельзя.
final class LoginViewController: UIViewController {

    static let storyboardID = "LoginViewController"

    // MARK: - Outlets

    @IBOutlet private weak var botaImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var emailField: UITextField!
    @IBOutlet private weak var passwordField: UITextField!
    @IBOutlet private weak var errorLabel: UILabel!
    @IBOutlet private weak var loginButton: UIButton!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!

    // MARK: - Properties

    weak var delegate: LoginViewControllerDelegate?
    private let authService = AuthService()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        // Без входа приложением пользоваться нельзя, поэтому свайпом вниз экран не закрывается.
        isModalInPresentation = true
        botaImageView.image = BotaPose.hello.image
        titleLabel.font = ZholFont.font(.bold, size: 30, style: .largeTitle)
        emailField.delegate = self
        passwordField.delegate = self
        errorLabel.isHidden = true
    }

    // MARK: - Login

    private func logIn() {
        let email = (emailField.text ?? "").trimmingCharacters(in: .whitespaces)
        let password = passwordField.text ?? ""
        guard !email.isEmpty, !password.isEmpty else {
            showError("Введите почту и пароль.")
            return
        }

        view.endEditing(true)
        setLoading(true)
        authService.signIn(email: email, password: password) { [weak self] result in
            guard let self else { return }
            self.setLoading(false)
            switch result {
            case .success:
                self.delegate?.loginViewControllerDidLogIn(self)
                self.dismiss(animated: true)
            case .failure(let error):
                self.botaImageView.image = BotaPose.support.image
                self.showError(error.userMessage)
            }
        }
    }

    private func setLoading(_ isLoading: Bool) {
        loginButton.isEnabled = !isLoading
        errorLabel.isHidden = true
        if isLoading {
            spinner.startAnimating()
        } else {
            spinner.stopAnimating()
        }
    }

    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
    }

    // MARK: - Actions

    @IBAction private func loginTapped(_ sender: UIButton) {
        logIn()
    }
}

// MARK: - UITextFieldDelegate

extension LoginViewController: UITextFieldDelegate {

    /// «Далее» на клавиатуре переводит на пароль, «Готово» — входит.
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === emailField {
            passwordField.becomeFirstResponder()
        } else {
            logIn()
        }
        return true
    }
}

// MARK: - UIViewController + login

extension UIViewController {
    /// Показывает экран входа. Используют карта и ауыл, поэтому код один — в расширении.
    func presentLogin(delegate: LoginViewControllerDelegate) {
        guard presentedViewController == nil else { return }
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let login = storyboard.instantiateViewController(
            withIdentifier: LoginViewController.storyboardID
        ) as? LoginViewController else { return }
        login.delegate = delegate
        login.modalPresentationStyle = .fullScreen
        present(login, animated: true)
    }
}
