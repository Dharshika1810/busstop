import 'package:latlong2/latlong.dart';

class BusStop {
  final String id, name, district, landmark, verification; // osm_unverified | verified
  final double lat, lng;
  const BusStop({required this.id, required this.name, required this.district,
      required this.lat, required this.lng, this.landmark = '', this.verification = 'osm_unverified'});
  LatLng get pos => LatLng(lat, lng);
  factory BusStop.fromMap(String id, Map<String, dynamic> m) => BusStop(
      id: id, name: m['stop_name'] ?? 'Unnamed stop', district: m['district'] ?? '',
      lat: (m['latitude'] as num).toDouble(), lng: (m['longitude'] as num).toDouble(),
      landmark: m['nearby_landmark'] ?? '', verification: m['verification_status'] ?? 'osm_unverified');
  Map<String, dynamic> toMap() => {'stop_id': id, 'stop_name': name, 'district': district,
      'latitude': lat, 'longitude': lng, 'nearby_landmark': landmark, 'verification_status': verification};
}

class BusRoute {
  final String id, name, start, destination, direction;
  final List<String> orderedStopIds;
  const BusRoute({required this.id, required this.name, required this.start,
      required this.destination, required this.direction, required this.orderedStopIds});
  factory BusRoute.fromMap(String id, Map<String, dynamic> m) => BusRoute(
      id: id, name: m['route_name'] ?? '', start: m['starting_point'] ?? '',
      destination: m['destination'] ?? '', direction: m['route_direction'] ?? '',
      orderedStopIds: List<String>.from(m['ordered_bus_stops'] ?? []));
}
