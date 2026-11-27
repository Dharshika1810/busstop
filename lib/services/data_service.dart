import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bus_stop.dart';
import 'overpass_service.dart';

class DataService {
  Future<List<BusStop>> stops() async {
    try {
      final s = await FirebaseFirestore.instance.collection('bus_stops').get();
      final l = s.docs.map((d) => BusStop.fromMap(d.id, d.data())).toList();
      if (l.isNotEmpty) return l;
    } catch (_) {}
    return OverpassService().fetchSalemStops(); // fallback: OSM data (unverified)
  }
  Future<List<BusRoute>> routes() async {
    try {
      final s = await FirebaseFirestore.instance.collection('bus_routes').get();
      return s.docs.map((d) => BusRoute.fromMap(d.id, d.data())).toList();
    } catch (_) { return []; }
  }
  Future<void> saveStop(BusStop s) => FirebaseFirestore.instance.collection('bus_stops').doc(s.id).set(s.toMap());
  Future<void> verify(String id) => FirebaseFirestore.instance.collection('bus_stops').doc(id).update({'verification_status': 'verified'});

  Future<List<String>> recents() async => (await SharedPreferences.getInstance()).getStringList('recents') ?? [];
  Future<void> addRecent(String name) async {
    final p = await SharedPreferences.getInstance();
    final l = p.getStringList('recents') ?? [];
    l.remove(name); l.insert(0, name);
    await p.setStringList('recents', l.take(10).toList());
  }
  Future<List<double>> thresholds() async {
    final p = await SharedPreferences.getInstance();
    return [p.getDouble('a1') ?? 1000, p.getDouble('a2') ?? 500, p.getDouble('a3') ?? 150];
  }
}
