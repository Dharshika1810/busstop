import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../models/bus_stop.dart';
import '../services/alert_engine.dart';
import '../services/data_service.dart';
import '../services/tracking_service.dart';

class JourneyScreen extends StatefulWidget {
  final BusStop dest;
  final List<BusStop> stops;
  final List<BusRoute> routes;
  const JourneyScreen(this.dest, this.stops, this.routes, {super.key});
  @override State<JourneyScreen> createState() => _J();
}

class _J extends State<JourneyScreen> with WidgetsBindingObserver {
  final t = TrackingService();
  StreamSubscription? sub;
  bool running = false, routeBased = false;
  String info = 'Ready. Tap Start Journey.';
  double? remaining;

  @override void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); t.init(); }
  @override void dispose() { WidgetsBinding.instance.removeObserver(this); sub?.cancel(); t.stop(); super.dispose(); }

  Future<void> start() async {
    final err = await t.ensurePermissions();
    if (err != null) { setState(() => info = err); return; }
    setState(() => info = 'Getting GPS fix...');
    final pos = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 30));
    final byId = {for (final s in widget.stops) s.id: s};
    final pts = <dynamic>[]; routeBased = false;
    for (final r in widget.routes) {
      final i = r.orderedStopIds.indexOf(widget.dest.id);
      if (i <= 0) continue;
      final seq = r.orderedStopIds.sublist(0, i + 1).map((id) => byId[id]).whereType<BusStop>().toList();
      if (seq.length < 2) continue;
      // start from the stop nearest to the passenger, but only stops BEFORE destination (correct direction)
      var n = 0; var best = double.infinity;
      for (var k = 0; k < seq.length - 1; k++) {
        final d = Geolocator.distanceBetween(pos.latitude, pos.longitude, seq[k].lat, seq[k].lng);
        if (d < best) { best = d; n = k; }
      }
      pts.addAll(seq.sublist(n).map((s) => s.pos)); routeBased = true; break;
    }
    if (pts.isEmpty) { pts..add(LatLng(pos.latitude, pos.longitude))..add(widget.dest.pos); }
    final th = await DataService().thresholds();
    final engine = AlertEngine(pts.cast(), AlertConfig(thresholds: th));
    await DataService().addRecent(widget.dest.name);
    await t.start(engine, widget.dest.name);
    sub = t.status.stream.listen((r) {
      if (!mounted) return;
      setState(() { info = r.status; remaining = r.remaining; });
      if (r.level != null) _alert(r.level!);
    });
    setState(() { running = true; info = routeBased ? 'Tracking on bus route' : 'No route data: using straight line (less reliable)'; });
  }

  void _alert(int level) => showDialog(context: context, builder: (_) => AlertDialog(
    icon: const Icon(Icons.notifications_active, size: 48, color: Colors.orange),
    title: Text(level == 2 ? 'Get down now!' : 'Destination approaching'),
    content: Text('${widget.dest.name} - ${remaining?.round() ?? '?'} m to go', style: const TextStyle(fontSize: 18)),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))]));

  @override void didChangeAppLifecycleState(AppLifecycleState s) {} // tracking continues via foreground service

  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Journey')),
    body: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Destination'), Text(widget.dest.name, style: Theme.of(c).textTheme.headlineMedium),
      const SizedBox(height: 24),
      Text(remaining == null ? '-- km' : '${(remaining! / 1000).toStringAsFixed(2)} km', style: Theme.of(c).textTheme.displayMedium),
      const Text('distance along route (no ETA shown: speed data not reliable)'),
      const SizedBox(height: 16), Text(info),
      const Spacer(),
      SizedBox(width: double.infinity, height: 56, child: FilledButton(
        onPressed: running ? () { t.stop(); setState(() { running = false; info = 'Journey stopped'; }); } : start,
        child: Text(running ? 'Stop Journey' : 'Start Journey'))),
    ])));
}
