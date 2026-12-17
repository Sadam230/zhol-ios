# API «Жол» — документация для iOS-клиента

Сервер: Django REST Framework, адрес `https://kazakh-ai-tutor.onrender.com`.
Это бэкенд дипломного проекта «Жол» (веб-приложение для изучения казахского языка).
Справочник грамматики и алфавит — публичные. Карта, уроки и ауыл требуют входа:
заголовок `Authorization: Bearer <токен>`. Нет токена или он истёк — ответ 401.

> Сервер на бесплатном тарифе Render «засыпает» после ~15 минут без запросов.
> Первый запрос после сна идёт до минуты, поэтому в приложении таймаут 90 секунд.

Все ответы — JSON, кодировка UTF-8. Ошибка — HTTP-код 4xx/5xx и `{"detail": "текст"}`.

## GET /grammar

Справочник грамматики: 6 разделов, внутри темы.

```json
[
  {
    "code": "phonetics",
    "title_kk": "Дыбыстар",
    "title_ru": "Звуки",
    "about_kk": "Үндестік заңы, дыбыс алмасуы",
    "about_ru": "Гармония гласных, чередования",
    "topics": [
      {
        "id": "harmony",
        "title_kk": "Дауыс үндестігі",
        "title_ru": "Сингармонизм (гармония гласных)",
        "cefr": "A1",
        "summary": "Аффикс повторяет твёрдость или мягкость последнего гласного слова."
      }
    ]
  }
]
```

## GET /grammar/{id}

Одна тема целиком. `{id}` — поле `id` из списка, например `/grammar/harmony`. Если темы нет — 404.

```json
{
  "id": "harmony",
  "title_kk": "Дауыс үндестігі",
  "title_ru": "Сингармонизм (гармония гласных)",
  "cefr": "A1",
  "summary": "Аффикс повторяет твёрдость или мягкость последнего гласного слова.",
  "body": ["Гласные делятся на твёрдые…", "В заимствованиях…"],
  "table": {
    "headers": ["Последний гласный", "Вариант аффикса", "Примеры"],
    "rows": [["а, о, ұ, ы — твёрдые", "-лар, -да, -ға, -ым", "балалар, қалада, тауға, қызым"]]
  },
  "examples": [{ "kk": "Мен қалаға барамын.", "ru": "Я еду в город." }],
  "tip": "Смотрят на последний гласный, а не на первый…",
  "rules": ["HARM-1", "HARM-2"],
  "section": { "code": "phonetics", "title_kk": "Дыбыстар", "title_ru": "Звуки" },
  "levels": [{ "id": 2, "code": "a1_02_vowel_harmony", "order": 2, "title": "…", "unlocked": null }],
  "personal": null
}
```

`tip` может быть пустой строкой или `null`. `personal` и `unlocked` заполняются только для вошедшего ученика — iOS-клиент их не использует.

## GET /alphabet

42 буквы казахского алфавита.

```json
[
  {
    "position": 2,
    "upper": "Ә",
    "lower": "ә",
    "kind": "vowel",
    "harmony_class": "zhinishke",
    "is_kazakh_specific": true,
    "note": null
  }
]
```

- `kind`: `vowel` (гласная), `consonant` (согласная), `sign` (знак ъ/ь)
- `harmony_class`: `zhuan` (твёрдая), `zhinishke` (мягкая), `neutral`
- `is_kazakh_specific`: буквы, которых нет в русском (ә, ғ, қ, ң, ө, ұ, ү, һ, і)

---

# Вход

## POST https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=FIREBASE_API_KEY

Firebase Authentication REST API ([документация](https://firebase.google.com/docs/reference/rest/auth#section-sign-in-email-password)).

```json
{ "email": "student@mail.kz", "password": "…", "returnSecureToken": true }
```
Ответ: `{"idToken": "…", …}`. Ошибка: HTTP 400, `{"error": {"message": "INVALID_LOGIN_CREDENTIALS"}}`.

## POST /auth/firebase

Меняет Firebase `idToken` на токен сессии «Жол» (JWT на 30 дней).

```json
{ "id_token": "…" }
```
Ответ: `{"user_id": 1, "access_token": "eyJ…", "token_type": "bearer"}`.

# Нужен вход

## GET /users/me
`{"id": 1, "name": "Айгерим", "username": "…", "avatar": "c0", "interests": []}`

## GET /users/me/jamby
`{"balance": 42, "today": 12, "events": [...], "rules": {...}}`

## GET /levels/progress

Уровни карты с прогрессом ученика. Следующий уровень открывается, когда решено ≥ 50% заданий предыдущего.
Звёзды: ≥ 90% — 3, ≥ 75% — 2, ≥ 50% — 1.

```json
[{ "id": 1, "code": "a1_01_alphabet", "title": "Алфавит", "cefr_section": "A1", "order": 1,
   "description": "Қазақ тіліне тән 9 ерекше әріппен танысу.", "exercise_count": 8,
   "completed_count": 0, "stars": 0, "unlocked": true }]
```

## GET /levels/{id}/exercises

Задания урока. `exercise_type`: `choice` (выбор), `reading` (вопрос к тексту, есть `passage`),
`build` (собери предложение: `options` — слова-плитки), `listen` (диктант — iOS-версия не показывает).

```json
[{ "id": 1, "skill_id": 10, "prompt": "Мына әріптердің қайсысы — «Ә» (жіңішке А)?",
   "prompt_ru": "Какая из этих букв — «Ә» (мягкое А)?", "options": ["А", "Ә", "Ы", "Е"],
   "exercise_type": "choice", "passage": null }]
```

## POST /progress/submit

```json
{ "exercise_id": 1, "answer": "Ә", "response_ms": 3200 }
```
Ответ: верно ли, правильный ответ, подсказка и начисленные жамбы.
```json
{ "is_correct": false, "correct_answer": "Ә",
  "explanation": "Ә — қазақ тіліне тән дауысты дыбыс, орыс алфавитінде жоқ.",
  "jamby": { "earned": [], "balance": 0 }, "chance_before": 0.34, "chance_after": 0.32 }
```
Закрытый уровень — 403 `{"detail": "Level is locked"}`.

## GET /auyl

```json
{ "balance": 120, "level": 1, "max_level": 21, "streak_days": 3,
  "buildings": [{ "kind": "well", "title_kk": "Құдық", "title_ru": "Колодец", "section": "A1",
                  "level": 0, "max_level": 3, "next_price": 50, "locked": false,
                  "levels_left": 0, "affordable": true }] }
```

## POST /auyl/build

```json
{ "kind": "well", "level": 1 }
```
Ответ — новое состояние ауыла (как GET /auyl). Ошибки — 409/403 с `code`: `not_enough` (мало жамбы),
`locked` (раздел A2 ещё закрыт), `max_level`, `no_space`.
