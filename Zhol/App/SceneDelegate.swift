import UIKit

// MARK: - SceneDelegate

/// Окно и первый экран создаёт Main.storyboard (ключ UISceneStoryboardFile в Info.plist),
/// поэтому здесь ничего не нужно собирать вручную.
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard scene is UIWindowScene else { return }
    }
}
