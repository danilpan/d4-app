import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../ble/display_link.dart';
import '../models/display_config.dart';
import '../models/display_status.dart';
import '../state/app_state.dart';

const _bg = Color(0xFF15131F);
const _card = Color(0xFF211E31);
const _accent = Color(0xFFBDB8EC);

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    // Показать результат последнего действия один раз.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final m = s.message;
      if (m != null && context.mounted) {
        s.message = null;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
      }
    });

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(backgroundColor: _bg, title: const Text('Display configuration')),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          _ConnectionCard(s),
          if (s.status != null) _ChainCard(s.status!),
          const _Header('Choose your gauges'),
          _GaugeList(s),
          const _Header('Display time'),
          _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("Set your display to this phone's current time and time zone."),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: s.link.state == LinkState.connected ? s.syncTime : null,
              child: const Text('Sync time with phone'),
            ),
          ])),
          const _Header('Display photo'),
          _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("Choose a photo for your display's photo page in the App."),
            const SizedBox(height: 12),
            if (s.photo != null)
              Center(
                child: ClipOval(child: Image.memory(s.photo!, width: 120, height: 120, fit: BoxFit.cover)),
              ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () async {
                final f = await ImagePicker().pickImage(source: ImageSource.gallery);
                if (f != null) s.setPhoto(await f.readAsBytes());
              },
              child: Text(s.photo == null ? 'Choose photo' : 'Change photo'),
            ),
            const SizedBox(height: 8),
            if (s.photoProgress != null) LinearProgressIndicator(value: s.photoProgress),
            if (s.photoProgress == null)
              FilledButton(
                onPressed: (s.photo != null && s.link.state == LinkState.connected) ? s.sendPhoto : null,
                child: const Text('Send to display'),
              ),
            const SizedBox(height: 6),
            const Text('Enable "Photo" in the gauge list to show it on the display.',
                style: TextStyle(fontSize: 12, color: Colors.white54)),
          ])),
          _Header('Brightness · ${s.config.brightness}%'),
          Slider(
            value: s.config.brightness.toDouble(),
            min: 5,
            max: 100,
            divisions: 95,
            onChanged: (v) => s.setBrightness(v.round()),
          ),
          const _Header('Temperature'),
          _Units<TempUnit>(TempUnit.values, s.config.temp, (u) => u.label, s.setTemp),
          const _Header('Pressure'),
          _Units<PressureUnit>(PressureUnit.values, s.config.pressure, (u) => u.label, s.setPressure),
          const _Header('Volume'),
          _Units<VolumeUnit>(VolumeUnit.values, s.config.volume, (u) => u.label, s.setVolume),
          const SizedBox(height: 12),
          const Text('Attitude calibration is available in Settings on your display.',
              style: TextStyle(fontSize: 12, color: Colors.white54)),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: s.save,
            style: FilledButton.styleFrom(backgroundColor: _accent, foregroundColor: _bg, minimumSize: const Size.fromHeight(52)),
            child: Text(s.dirty ? 'Save settings' : 'Save settings (no changes)'),
          ),
        ],
      ))),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
        child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _accent)),
      );
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14)),
        child: child,
      );
}

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard(this.s);
  final AppState s;
  @override
  Widget build(BuildContext context) {
    final st = s.link.state;
    final text = switch (st) {
      LinkState.connected => 'Connected: ${s.link.deviceName}',
      LinkState.scanning => 'Searching for display…',
      LinkState.connecting => 'Connecting…',
      LinkState.disconnected => 'Display not connected',
    };
    final busy = st == LinkState.scanning || st == LinkState.connecting;
    return _Card(
      child: Row(children: [
        Icon(st == LinkState.connected ? Icons.bluetooth_connected : Icons.bluetooth, color: _accent),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
        if (busy) const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
        if (!busy)
          TextButton(
            onPressed: st == LinkState.connected ? s.link.disconnect : s.connect,
            child: Text(st == LinkState.connected ? 'Disconnect' : 'Connect'),
          ),
      ]),
    );
  }
}

class _GaugeList extends StatelessWidget {
  const _GaugeList(this.s);
  final AppState s;
  @override
  Widget build(BuildContext context) {
    final c = s.config;
    return _Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${c.enabled.length} of ${c.gaugeOrder.length} selected · drag to set the swipe order',
            style: const TextStyle(color: Colors.white70)),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onReorderItem: s.reorder,
          children: [
            for (final g in c.gaugeOrder)
              CheckboxListTile(
                key: ValueKey(g.id),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: _accent,
                checkColor: _bg,
                title: Text(g.title),
                value: c.enabled.contains(g),
                onChanged: (v) => s.toggleGauge(g, v ?? false),
                secondary: const Icon(Icons.drag_handle, color: Colors.white38),
              ),
          ],
        ),
      ]),
    );
  }
}

class _Units<T> extends StatelessWidget {
  const _Units(this.values, this.current, this.label, this.onChanged);
  final List<T> values;
  final T current;
  final String Function(T) label;
  final void Function(T) onChanged;
  @override
  Widget build(BuildContext context) => SegmentedButton<T>(
        segments: [for (final v in values) ButtonSegment(value: v, label: Text(label(v)))],
        selected: {current},
        onSelectionChanged: (sel) => onChanged(sel.first),
      );
}

/// Состояние цепочки: телефон - дисплей - OBD-узел.
class _ChainCard extends StatelessWidget {
  const _ChainCard(this.st);
  final DisplayStatus st;

  @override
  Widget build(BuildContext context) {
    final node = st.nodeLinked
        ? 'OBD module: connected (data ${st.nodeAgeS} s ago)'
        : (st.nodeAgeS < 0 ? 'OBD module: not seen yet' : 'OBD module: no signal for ${st.nodeAgeS} s');
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _row(Icons.circle, _accent, 'Display: connected'),
          const SizedBox(height: 6),
          _row(Icons.circle, st.nodeLinked ? _accent : Colors.orangeAccent, node),
          if (st.vbat != null) ...[
            const SizedBox(height: 6),
            _row(Icons.battery_charging_full, _accent, 'Battery: ${st.vbat!.toStringAsFixed(1)} V'),
          ],
          if (st.dtcPresent) ...[
            const SizedBox(height: 6),
            _row(Icons.warning_amber, Colors.orangeAccent, 'Engine reports fault codes'),
          ],
          const SizedBox(height: 6),
          _row(Icons.phone_iphone, _accent, 'Phones paired: ${st.phones}'),
        ]),
      ),
    );
  }

  Widget _row(IconData icon, Color color, String text) => Row(children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ]);
}
