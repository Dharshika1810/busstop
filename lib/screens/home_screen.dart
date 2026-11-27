import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/bus_stop.dart';
import '../services/data_service.dart';
import 'journey_screen.dart';
import 'map_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _H();
}
class _H extends State<HomeScreen> {
  final ds = DataService();
  List<BusStop> stops = []; List<BusRoute> routes = []; List<String> recents = [];
  List<BusStop> nearby = [];
  BusStop? dest; bool loading = true; String? error;

  @override void initState() { super.initState(); load(); }
  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      stops = await ds.stops(); routes = await ds.routes(); recents = await ds.recents();
      final p = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 20));
      nearby = ([...stops]..sort((a, b) => Geolocator.distanceBetween(p.latitude, p.longitude, a.lat, a.lng)
          .compareTo(Geolocator.distanceBetween(p.latitude, p.longitude, b.lat, b.lng)))).take(5).toList();
    } catch (e) { error = 'Check internet and GPS, then retry.'; }
    if (mounted) setState(() => loading = false);
  }
  Future<void> pick() async {
    final s = await Navigator.push<BusStop>(context, MaterialPageRoute(builder: (_) => SearchScreen(stops)));
    if (s != null) setState(() => dest = s);
  }
  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Row(children: [Icon(Icons.directions_bus), SizedBox(width: 8), Text('BusStop')]),
      actions: [IconButton(icon: const Icon(Icons.settings), onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const SettingsScreen())))]),
    body: loading ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(16), children: [
      if (error != null) Card(color: Colors.red.shade50, child: ListTile(title: Text(error!), trailing: TextButton(onPressed: load, child: const Text('Retry')))),
      InkWell(onTap: pick, child: Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.indigo.shade50, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [const Icon(Icons.search), const SizedBox(width: 12), Text(dest?.name ?? 'Where do you want to get down?', style: const TextStyle(fontSize: 18))]))),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.map), label: const Text('Bus Stop Map'), onPressed: () async {
          final s = await Navigator.push<BusStop>(c, MaterialPageRoute(builder: (_) => const MapScreen()));
          if (s != null) setState(() => dest = s); })),
        const SizedBox(width: 12),
        Expanded(child: FilledButton.icon(icon: const Icon(Icons.play_arrow), label: const Text('Start Journey'),
          onPressed: dest == null ? null : () => Navigator.push(c, MaterialPageRoute(builder: (_) => JourneyScreen(dest!, stops, routes))).then((_) => load()))),
      ]),
      const SizedBox(height: 20), const Text('Nearby bus stops', style: TextStyle(fontWeight: FontWeight.bold)),
      if (nearby.isEmpty) const Text('Not available (GPS off or no data)'),
      for (final s in nearby) ListTile(dense: true, leading: const Icon(Icons.place), title: Text(s.name), onTap: () => setState(() => dest = s)),
      const SizedBox(height: 12), const Text('Recent destinations', style: TextStyle(fontWeight: FontWeight.bold)),
      if (recents.isEmpty) const Text('No journeys yet'),
      for (final n in recents) ListTile(dense: true, leading: const Icon(Icons.history), title: Text(n), onTap: () {
        final m = stops.where((s) => s.name == n); if (m.isNotEmpty) setState(() => dest = m.first); }),
    ]));
}
