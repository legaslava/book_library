# Моя бібліотека (Flutter + Open Library + json-server)

## Що потрібно
- Flutter SDK 3.22 або новіший (`flutter doctor`)
- Node.js 18 або новіший (`node -v`)
- Google Chrome (найпростіший спосіб запуску)
- Інтернет для встановлення пакетів і пошуку книг

## Запуск
Розпакуйте архів. Потрібні два термінали.

**Термінал 1: сервер** (не закривайте його)

    cd book_library/server
    npm install
    npm start

Має з'явитися `Сервер запущено: http://localhost:3000`.

**Термінал 2: застосунок**

    cd book_library
    flutter create . --project-name book_library --platforms=web,android,windows
    flutter pub get
    flutter run -d chrome --web-port=5000

`flutter create .` потрібна лише першого разу: вона додає платформні папки,
яких немає в архіві. `--web-port=5000` зберігає сесію та кеш між запусками.

При першому вході оберіть **«Немає акаунта? Реєстрація»**.

### Android-емулятор
`flutter run` (адреса `10.0.2.2:3000` підставляється автоматично).

### Реальний телефон
Телефон і комп'ютер мають бути в одній Wi-Fi мережі:

    flutter run --dart-define=API_URL=http://IP_КОМП'ЮТЕРА:3000

Для release-збірки Android додайте дозвіл `android.permission.INTERNET`
в `android/app/src/main/AndroidManifest.xml` (у debug він уже є).

### Windows
`flutter run -d windows` (потрібна Visual Studio з C++ для desktop).

## Тести

    flutter test

## Реалізовано
| Вимога | Де в коді |
|---|---|
| Login / register, токен | `server/server.js`, `providers/auth_provider.dart` |
| Пошук (усе / назва / автор) | `services/open_library_service.dart` |
| Деталі: обкладинка, опис, автор, рік | `screens/book_details_screen.dart` |
| «Прочитані» / «Хочу прочитати», видалення | `providers/library_provider.dart` |
| Оцінка 1-5 та нотатка | `widgets/entry_editor.dart` |
| Кеш пошуку, offline-бібліотека | `services/cache_service.dart` |
| Login, Bottom navigation, екран деталей | `lib/screens/` |

## Як це працює
- **Авторизація.** Сервер видає токен формату JWT (HMAC SHA-256, 7 днів).
  Паролі зберігаються як scrypt-хеш із сіллю. Токен передається в
  `Authorization: Bearer ...`. Кожен користувач бачить лише свої `/mybooks`.
  Відповідь 401 повертає на екран входу.
- **Кеш пошуку.** Результати свіжі 1 годину, деталі книги 1 добу. Якщо мережі
  немає, показується застаріла копія. Зберігається до 50 записів.
- **Offline.** Бібліотека зберігається в `shared_preferences` окремо для кожного
  користувача. Offline доступний тільки перегляд: зміни потребують сервера.
  Обкладинки можуть не відображатися без інтернету.
- **Стан** керується через `provider`.

## Як показати offline-режим
1. Увійдіть і додайте кілька книг.
2. Зупиніть сервер (`Ctrl+C` у терміналі 1).
3. На вкладці «Моя бібліотека» натисніть «Оновити»: з'явиться напис
   «Offline», а книги залишаться.
4. Щоб перевірити кеш пошуку, повторіть попередній запит без інтернету:
   буде позначка «Результати з кешу».

## Якщо щось не працює
- **«Немає з'єднання з сервером»**: перевірте, чи запущений `npm start`.
- **Порт 3000 зайнятий**: у PowerShell `$env:PORT=3001; npm start`, а
  застосунок запускайте з `--dart-define=API_URL=http://localhost:3001`.
- **Порожній пошук**: шукайте англійською, наприклад `Harry Potter` або `Tolkien`.
- **Очистити дані сервера**: зупиніть сервер і замініть вміст
  `server/db.json` на `{ "users": [], "mybooks": [] }`.
