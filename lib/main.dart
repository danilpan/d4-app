import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'ble/ble_display_link.dart';
import 'ble/display_link.dart';
import 'ble/mock_display_link.dart';
import 'state/app_state.dart';
import 'ui/settings_page.dart';

// Настоящий BLE включается флагом сборки: --dart-define=REAL_BLE=true.
// По умолчанию - эмулятор дисплея (на стороне прошивки GATT ещё нет, а на web
// BLE недоступен).
const _realBle = bool.fromEnvironment('REAL_BLE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final DisplayLink link = (_realBle && !kIsWeb) ? BleDisplayLink() : MockDisplayLink();
  final state = AppState(link);
  await state.load();
  runApp(ChangeNotifierProvider.value(value: state, child: const D4App()));
}

class D4App extends StatelessWidget {
  const D4App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'D4 Display',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          colorSchemeSeed: const Color(0xFFBDB8EC),
          useMaterial3: true,
        ),
        home: const SettingsPage(),
      );
}
