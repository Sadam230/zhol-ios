# Шпаргалка к защите

Код, который вы не можете объяснить, получает 0 баллов. Пройдите по каждому файлу и проговорите вслух, что он делает.

## Как приложение работает (рассказ за 1 минуту)

1. Запуск → `Main.storyboard` создаёт `UITabBarController` с 4 вкладками: Жол, Грамматика, Әліпби, Ауыл.
2. Карта (`LevelMapViewController`) видит, что токена нет (`TokenStore`), и **модально** показывает вход.
3. Вход (`AuthService.signIn`) — два запроса: Firebase проверяет пароль и даёт `idToken` → сервер «Жол» меняет его
   на свой токен → токен в Keychain → **делегат** `LoginViewControllerDelegate` говорит карте «перезагрузись».
4. Карта грузит уровни (`GET /levels/progress`) и показывает их в `UITableView` со своей ячейкой `LevelCell`.
5. Нажатие на открытый уровень → **push** на урок, данные вперёд через `configure(level:zone:)`.
6. Урок: ответ → `POST /progress/submit` → сервер говорит, верно ли, и присылает подсказку → карточка снизу, Бота.
7. Последнее задание → **модальный** итог → закрытие → **замыкание** `onClose` → урок вызывает **делегат**
   `LessonViewControllerDelegate` → карта перезагружается, у уровня звёзды, следующий открыт.
8. Ауыл: `GET /auyl`, нажатие на постройку → подтверждение → `POST /auyl/build` → новое состояние.

## Требования → где в коде

| Требование | Где | Что сказать |
|---|---|---|
| Список из API | `LevelMapViewController`, `GrammarListViewController`, `AuylViewController` (collection) | |
| Своя ячейка, переиспользование | `LevelCell`, `BuildingCell`, `LetterCell`, `GrammarTopicCell` | `prepareForReuse` сбрасывает замок, картинку, тексты; `configure` выставляет **все** поля каждый раз |
| Детали, данные вперёд | `LevelMapViewController.prepare(for:sender:)` → `lesson.configure(level:zone:)` | ячейка из `sender` → `indexPath` → уровень |
| Данные назад: делегат | `LessonViewControllerDelegate`, `LoginViewControllerDelegate`, `FilterViewControllerDelegate` | свои протоколы, `weak var delegate`, протокол `AnyObject` |
| Данные назад: замыкание | `LessonResultViewController.onClose`, `TopicDetailViewController.onLearnedChange` | `[weak self]`, чтобы не было цикла удержания |
| Модальные экраны | вход, итог урока, фильтр | `isModalInPresentation = true` — нельзя смахнуть, пока не нажата кнопка |
| `UITabBarController` + `UINavigationController` | Main.storyboard | у каждой вкладки свой стек навигации |
| URLSession + Codable | `APIClient.send` | `dataTask` → ошибка сети → HTTP-код (401 → `unauthorized`) → пусто → `JSONDecoder` |
| POST с телом | `Endpoint.body`, `RequestBodies.swift` | тело — `Encodable`-структура, `JSONEncoder` |
| `CodingKeys` | все модели | `cefr_section` → `cefrSection`, `is_correct` → `isCorrect` |
| Главный поток | `APIClient.send` → `DispatchQueue.main.async` | `dataTask` отвечает на фоновом потоке, UIKit — только главный |
| Загрузка и ошибка | `StatusPresenter` + `ScreenState` | один тип на все экраны; ошибка с кнопкой «Повторить» |
| Сеть отдельно | `Networking/`, `Services/` | контроллер знает сервис, про URLSession не знает |
| Протокол с 2+ типами | `Endpoint`: 4 enum (`GrammarEndpoint`, `AlphabetEndpoint`, `ZholEndpoint`, `FirebaseEndpoint`) | значения по умолчанию и сборка URL — в расширении протокола |
| Расширения | каждый протокол таблицы/делегата — в своём `extension` с `// MARK:`; `UIView.applyCardStyle`, `UIButton.applyOptionStyle`, `UIViewController.presentLogin` | общая логика в одном месте (нет дублирования) |
| enum + switch | `LessonPhase`, `ExerciseType`, `BuildingState`, `OptionStyle`, `BotaPose`, `SceneZone`, `APIError`, `HTTPMethod` | у `BuildingState` есть связанные значения (цена, сколько уровней осталось) |
| Вычисляемые свойства | `Level.starsText`, `LessonOutcome.stars`, `Building.imageName`, `JambyBlock.earnedTotal` | |
| Функция с замыканием | `APIClient.send(_:as:completion:)` | `@escaping` — вызывается позже, после ответа сети |
| Коллекции | `Dictionary(grouping:)` на карте (A1/A2) и в алфавите; `Set` в `LearnedTopicsStore`; `reduce` в `JambyBlock` | |
| Нет force unwrap | только `@IBOutlet` и `as!` при `dequeue` своей ячейки | `guard let`, `if let`, `??`, `.map` |
| SPM | KeychainAccess → `TokenStore` | зачем: токен — секрет, Keychain шифрует |
| Нет ключей в коде | `Secrets.xcconfig` (в `.gitignore`) → `Info.plist` → `APIConfig.firebaseAPIKey` | |
| Вёрстка только в Storyboard | Main.storyboard | в коде нет констрейнтов; в коде только цвета, шрифт, скругления |
| 5+ компонентов | — | UILabel, UIButton, UIImageView, UITextField, UISwitch, UISegmentedControl, UIActivityIndicatorView, UIProgressView, UITextView, UIScrollView, UIStackView |

## Почему struct, а почему class

- **class:** контроллеры и ячейки — наследники UIKit. `AppDelegate`, `SceneDelegate` — наследники `UIResponder`.
- **struct:** все модели (`Level`, `Exercise`, `Building`…) — просто данные.
  `LessonSession` — структура: меняется только через `mutating`-методы, поэтому видно, где меняется состояние урока.
  `GrammarFilter` — экран фильтра меняет свою **копию**, список не меняется до «Применить».
- `APIClient`, сервисы, `TokenStore` — структуры: своего изменяемого состояния нет (оно в `URLSession` и Keychain).

## Частые вопросы

- **Почему вход в два шага?** Пароли хранит Firebase, а прогресс — сервер «Жол». Firebase подтверждает личность (`idToken`), сервер проверяет подпись Google и выдаёт свой токен.
- **Где хранится токен и почему не в UserDefaults?** В Keychain через KeychainAccess: он зашифрован, а UserDefaults — обычный файл.
- **Что будет, если токен истёк?** Сервер ответит 401 → `APIError.unauthorized` → карта удаляет токен и показывает вход.
- **Кто решает, верен ли ответ?** Сервер (`POST /progress/submit`). Приложение только показывает результат — так нельзя схитрить.
- **Почему нет диктантов?** Им нужна озвучка казахского текста; в звёзды и открытие уровней они не входят.
- **Зачем таймаут 90 секунд?** Бесплатный сервер Render «засыпает», первый запрос будит его до минуты.
- **Почему у кнопок вариантов `@IBOutlet private var optionButtons: [UIButton]!`?** Это outlet collection: 7 кнопок одним массивом, индекс кнопки = индекс варианта.

## Если попросят маленькое изменение на месте

- Поменять пороги звёзд: `LessonOutcome.stars`.
- Другая реакция Боты: `BotaPose` и места, где меняется `botaImageView.image` в `LessonViewController.showFeedback`.
- Текст ошибки: `APIError.userMessage`.
- Цвет кнопки варианта: `OptionStyle.background`.
