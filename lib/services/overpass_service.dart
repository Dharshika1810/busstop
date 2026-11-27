import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/bus_stop.dart';

/// Fetches OSM bus stops. Community data: always labelled "osm_unverified".
class OverpassService {
  static const bbox = '11.35,77.65,12.05,78.45'; // approx Salem district (south,west,north,east)
  Future<List<BusStop>> fetchSalemStops() async {
    final q = '[out:json][timeout:60];(node["highway"="bus_stop"]($bbox););out body;';
    final r = await http.post(Uri.parse('https://overpass-api.de/api/interpreter'), body: {'data': q})
        .timeout(const Duration(seconds: 70));
    if (r.statusCode != 200) throw Exception('Overpass error ${r.statusCode}');
    final els = jsonDecode(utf8.decode(r.bodyBytes))['elements'] as List;
    return els.map((e) {
      final t = (e['tags'] ?? {}) as Map;
      return BusStop(id: 'osm_${e['id']}', name: t['name'] ?? t['name:en'] ?? 'Unnamed stop',
          district: 'Salem', lat: (e['lat'] as num).toDouble(), lng: (e['lon'] as num).toDouble());
    }).toList();
  }
}
