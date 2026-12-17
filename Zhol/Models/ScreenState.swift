import Foundation

// MARK: - ScreenState

/// Состояние экрана, который грузит данные из сети.
enum ScreenState {
    case loading
    case loaded
    /// Данные есть, но под фильтр ничего не подошло.
    case empty(message: String)
    case failed(message: String)
}
