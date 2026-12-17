# Жол iOS

Казахский язык шаг за шагом: карта уровней, уроки с подсказками, верблюжонок Бота и свой ауыл за жамбы.

**Команда:** _Имя Фамилия_ (индивидуальный проект)

iOS-версия дипломного проекта «Жол» (Swift + UIKit + Storyboard). Данные, аккаунт и прогресс — с того же
сервера, что у веб-версии: ученик продолжает с того места, где остановился.

## API

Сервер «Жол» (Django REST Framework): `https://kazakh-ai-tutor.onrender.com`.
Вход — Firebase Authentication (REST API). Документация всех используемых запросов: **[API.md](API.md)**.

## Экраны

| Экран | Что делает |
|---|---|
| **Вход** (модальный) | Почта и пароль от аккаунта «Жол». Токен сохраняется в Keychain |
| **Жол** (карта) | Уровни A1/A2 со звёздами и замками, приветствие Боты, баланс жамбы |
| **Урок** (push с карты) | Задания: выбор ответа, вопрос к тексту, «собери предложение». После ответа — подсказка, почему так правильно, реакция Боты и жамбы |
| **Итог урока** (модальный) | Звёзды, верные ответы, заработанные жамбы. Результат уходит на карту через делегат, открывается следующий уровень |
| **Грамматика** | Справочник тем, поиск, фильтр (модальный, делегат), отметка «изучено» (замыкание) |
| **Әліпби** | 42 буквы: цвет — твёрдая/мягкая, ★ — буквы, которых нет в русском |
| **Ауыл** | Баланс жамбы, постройки (юрта, колодец, сад, табун, верблюды, базар, караван-сарай), покупка и улучшение |

## Скриншоты

> Положите скриншоты в папку `screenshots/` под этими именами.

| Вход | Карта | Урок | Подсказка | Итог |
|---|---|---|---|---|
| ![](screenshots/login.png) | ![](screenshots/map.png) | ![](screenshots/lesson.png) | ![](screenshots/feedback.png) | ![](screenshots/result.png) |

| Ауыл | Грамматика | Фильтр | Загрузка | Ошибка |
|---|---|---|---|---|
| ![](screenshots/auyl.png) | ![](screenshots/grammar.png) | ![](screenshots/filter.png) | ![](screenshots/loading.png) | ![](screenshots/error.png) |

## Swift-пакеты (SPM)

| Пакет | Зачем |
|---|---|
| [KeychainAccess](https://github.com/kishikawakatsumi/KeychainAccess) 4.2.2 | Хранит токен сессии в Keychain. Токен даёт доступ к аккаунту ученика, поэтому UserDefaults (обычный файл) не подходит. Системный API Keychain громоздкий (словари `kSecClass…`, коды `OSStatus`), пакет даёт простые `get` / `set` / `remove`. |

`Package.resolved` — в `Zhol.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/`.

## Графика

Маскот Бота, сцены уроков и постройки ауыла — из дипломного проекта «Жол» (SVG переведены в PNG @2x/@3x).
Шрифт — Onest (SIL Open Font License, файл `Zhol/Fonts/OFL-Onest.txt`).

## Как запустить

1. Скопируйте `Secrets.example.xcconfig` в `Secrets.xcconfig` и впишите ключ Firebase (веб-клиент проекта «Жол»).
   Файл `Secrets.xcconfig` в `.gitignore`, ключа в репозитории нет.
2. Откройте `Zhol.xcodeproj` (Xcode 16+), дождитесь загрузки пакета, нажмите ▶.
3. Войдите аккаунтом «Жол». Регистрация — в веб-версии «Жол».

Сервер на бесплатном тарифе «засыпает»: первый запрос может идти до минуты.

## Структура

```
Zhol/
├── App/          AppDelegate, SceneDelegate
├── Theme/        цвета «Жол 2.0», шрифт Onest, Бота, зоны карты
├── Models/       структуры и enum (Codable, CodingKeys)
├── Networking/   APIClient (URLSession), Endpoint, APIError, тела запросов
├── Services/     AuthService, LearningService, AuylService, GrammarService, AlphabetService
├── Storage/      TokenStore (Keychain), LearnedTopicsStore (UserDefaults)
├── Common/       StatusPresenter — загрузка / ошибка / пусто для всех экранов
├── Screens/      контроллеры и ячейки по экранам
├── Main.storyboard, LaunchScreen.storyboard
└── Assets.xcassets, Fonts/
```
