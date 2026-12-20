# D4 App

Приложение (Flutter, iPhone) для настройки дисплея D4 по BLE: список виджетов и их порядок,
единицы, яркость, синхронизация времени, фото. Протокол - `docs/ble_protocol.md`.

    flutter pub get
    flutter test
    flutter run -d chrome            # предпросмотр UI с эмулятором дисплея (BLE в web недоступен)
    flutter run -d <iphone>          # нужен Xcode; для настоящего BLE: --dart-define=REAL_BLE=true

Статус: UI и локальное хранение готовы; настоящий BLE (`lib/ble/ble_display_link.dart`) не проверен -
на стороне прошивки дисплея GATT ещё нет. По умолчанию используется `MockDisplayLink`.
