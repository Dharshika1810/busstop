import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../models/bus_stop.dart';
import '../services/overpass_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<BusStop> stops = [];
  LatLng? me;
  String? error;
  bool loading = true;
  String query = '';

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      stops = await OverpassService().fetchSalemStops();
      final p = await Geolocator.getCurrentPosition();
      me = LatLng(p.latitude, p.longitude);
    } catch (e) { error = 'Could not load data. Check internet/GPS. ($e)'; }
    if (mounted) setState(() => loading = false);
  }

  @override Widget build(BuildContext context) {
    final shown = stops.where((s) => s.name.toLowerCase().contains(query.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: TextField(decoration: const InputDecoration(hintText: 'Search bus stop', border: InputBorder.none),
          onChanged: (v) => setState(() => query = v))),
      body: loading ? const Center(child: CircularProgressIndicator())
        : Column(children: [
            if (error != null) MaterialBanner(content: Text(error!), actions: [TextButton(onPressed: () { setState(() { loading = true; error = null; }); _load(); }, child: const Text('Retry'))]),
            Expanded(child: FlutterMap(
              options: MapOptions(initialCenter: me ?? const LatLng(11.6643, 78.1460), initialZoom: 12),
              children: [
                TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.busstop'),
                MarkerLayer(markers: [
                  for (final s in shown) Marker(point: s.pos, width: 40, height: 40,
                    child: GestureDetector(onTap: () => _details(s), child: const Icon(Icons.directions_bus, color: Colors.indigo))),
                  if (me != null) Marker(point: me!, child: const Icon(Icons.my_location, color: Colors.blue)),
                ]),
                const RichAttributionWidget(attributions: [TextSourceAttribution('© OpenStreetMap contributors')]),
              ])),
          ]));
  }

  void _details(BusStop s) => showModalBottomSheet<BusStop>(context: context, builder: (_) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(s.name, style: Theme.of(context).textTheme.titleLarge),
      Text('District: ${s.district}'), Text('Lat/Lng: ${s.lat}, ${s.lng}'),
      Text('Status: ${s.verification}'), const SizedBox(height: 12),
      FilledButton(onPressed: () => Navigator.pop(context, s), child: const Text('Select as destination')),
    ]))).then((r) { if (r != null && mounted) Navigator.pop(context, r); });
}
