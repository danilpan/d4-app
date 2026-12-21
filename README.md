# D4 App

Приложение (Flutter, iPhone) для настройки дисплея D4 по BLE: список виджетов и их порядок,
единицы, яркость, синхронизация времени, фото. Протокол - `docs/ble_protocol.md`.

    flutter pub get
    flutter test
    flutter run -d chrome            # предпросмотр UI с эмулятором дисплея (BLE в web недоступен)
    flutter run -d <iphone>          # нужен Xcode; для настоящего BLE: --dart-define=REAL_BLE=true

## Запуск на iPhone (Xcode ещё не установлен на Mac)

1. Установить Xcode из App Store (~десятки ГБ), открыть один раз и принять лицензию.
2. `sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer` и `sudo xcodebuild -runFirstLaunch`
3. `brew install cocoapods`
4. Проверить: `flutter doctor` (раздел Xcode должен стать зелёным).
5. Открыть `ios/Runner.xcworkspace` в Xcode -> Runner -> Signing & Capabilities: выбрать Team (бесплатного
   Apple ID хватает для установки на свой iPhone, подпись живёт 7 дней), при необходимости поменять Bundle Identifier.
6. iPhone по USB, режим разработчика включён: `flutter run -d <iphone> --dart-define=REAL_BLE=true`
   (без флага - эмулятор дисплея).

BLE-библиотека `flutter_blue_plus` объявлена как личное/некоммерческое использование (`License.nonprofit`,
`lib/ble/ble_display_link.dart`); при коммерческом использовании нужна платная лицензия.

Статус: UI, локальное хранение, передача фото (кодирование проверено тестами) готовы; настоящий BLE
(`lib/ble/ble_display_link.dart`) на реальном дисплее и iPhone не проверен. По умолчанию используется `MockDisplayLink`.
