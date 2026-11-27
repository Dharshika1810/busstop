import 'package:flutter/material.dart';
import '../models/bus_stop.dart';

class SearchScreen extends StatefulWidget {
  final List<BusStop> stops;
  const SearchScreen(this.stops, {super.key});
  @override State<SearchScreen> createState() => _S();
}
class _S extends State<SearchScreen> {
  String q = '';
  @override Widget build(BuildContext c) {
    final l = widget.stops.where((s) => s.name.toLowerCase().contains(q.toLowerCase())).take(100).toList();
    return Scaffold(
      appBar: AppBar(title: TextField(autofocus: true, style: const TextStyle(fontSize: 18),
        decoration: const InputDecoration(hintText: 'Search destination (e.g. Omalur)', border: InputBorder.none),
        onChanged: (v) => setState(() => q = v))),
      body: l.isEmpty ? const Center(child: Text('No bus stop found. Admin can add it from Settings.'))
        : ListView(children: [for (final s in l) ListTile(leading: const Icon(Icons.directions_bus),
            title: Text(s.name), subtitle: Text(s.verification == 'verified' ? 'Verified' : 'Unverified (OSM)'),
            onTap: () => Navigator.pop(c, s))]));
  }
}
