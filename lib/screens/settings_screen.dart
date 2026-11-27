import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bus_stop.dart';
import '../services/data_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override State<SettingsScreen> createState() => _St();
}
class _St extends State<SettingsScreen> {
  List<double> v = [1000, 500, 150];
  final name = TextEditingController(), lat = TextEditingController(), lng = TextEditingController();
  @override void initState() { super.initState(); DataService().thresholds().then((t) => setState(() => v = t)); }
  Future<void> save(int i, double x) async {
    final p = await SharedPreferences.getInstance(); await p.setDouble('a${i + 1}', x); setState(() => v[i] = x);
  }
  @override Widget build(BuildContext c) => Scaffold(appBar: AppBar(title: const Text('Settings')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Alert distances (metres)', style: TextStyle(fontWeight: FontWeight.bold)),
      for (var i = 0; i < 3; i++) Row(children: [SizedBox(width: 70, child: Text('Alert ${i + 1}')),
        Expanded(child: Slider(value: v[i], min: 50, max: 2000, divisions: 39, label: '${v[i].round()} m', onChanged: (x) => save(i, x))),
        Text('${v[i].round()}')]),
      const Divider(), const Text('Admin: add bus stop (use GPS values you checked on site)', style: TextStyle(fontWeight: FontWeight.bold)),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'Stop name')),
      TextField(controller: lat, decoration: const InputDecoration(labelText: 'Latitude'), keyboardType: TextInputType.number),
      TextField(controller: lng, decoration: const InputDecoration(labelText: 'Longitude'), keyboardType: TextInputType.number),
      const SizedBox(height: 8),
      FilledButton(onPressed: () async {
        final la = double.tryParse(lat.text), ln = double.tryParse(lng.text);
        if (name.text.isEmpty || la == null || ln == null) { ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Fill all fields correctly'))); return; }
        try {
          await DataService().saveStop(BusStop(id: 'user_${DateTime.now().millisecondsSinceEpoch}', name: name.text, district: 'Salem', lat: la, lng: ln, verification: 'verified'));
          if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Saved to Firestore')));
        } catch (e) { if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('Failed (Firebase set up?): $e'))); }
      }, child: const Text('Save verified stop')),
    ]));
}
