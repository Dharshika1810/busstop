import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class AlertConfig {
  final List<double> thresholds; // metres ALONG route, descending
  final double maxAccuracy, maxOffRoute;
  const AlertConfig({this.thresholds = const [1000, 500, 150], this.maxAccuracy = 50, this.maxOffRoute = 400});
}

class AlertResult {
  final int? level; // index into thresholds; null = no alert
  final double? remaining;
  final String status;
  const AlertResult(this.level, this.remaining, this.status);
}

/// [route] = ordered stop positions in travel direction, ending at the destination.
/// Distance is measured along the route, alerts need good accuracy, being on-route,
/// forward progress, and each level fires once.
class AlertEngine {
  final List<LatLng> route;
  final AlertConfig cfg;
  final _d = const Distance();
  final List<double> _cum = [0];
  final Set<int> _fired = {};
  double? _maxProgress;
  int _backwards = 0;

  AlertEngine(this.route, [this.cfg = const AlertConfig()]) {
    for (var i = 1; i < route.length; i++) { _cum.add(_cum.last + _d(route[i - 1], route[i])); }
  }

  (double, double) _project(LatLng p) {
    double best = double.infinity, prog = 0;
    for (var i = 0; i < route.length - 1; i++) {
      final a = route[i], b = route[i + 1];
      final k = cos(a.latitude * pi / 180);
      final ax = a.longitude * 111320 * k, ay = a.latitude * 110574;
      final bx = b.longitude * 111320 * k, by = b.latitude * 110574;
      final px = p.longitude * 111320 * k, py = p.latitude * 110574;
      final dx = bx - ax, dy = by - ay, len2 = dx * dx + dy * dy;
      final t = len2 == 0 ? 0.0 : (((px - ax) * dx + (py - ay) * dy) / len2).clamp(0.0, 1.0);
      final dist = sqrt(pow(px - (ax + t * dx), 2) + pow(py - (ay + t * dy), 2));
      if (dist < best) { best = dist; prog = _cum[i] + t * (_cum[i + 1] - _cum[i]); }
    }
    return (prog, best);
  }

  AlertResult update(Position pos) {
    if (pos.accuracy > cfg.maxAccuracy) return const AlertResult(null, null, 'Weak GPS - waiting for better signal');
    final (prog, lateral) = _project(LatLng(pos.latitude, pos.longitude));
    if (lateral > cfg.maxOffRoute) return const AlertResult(null, null, 'Not on the selected route');
    final remaining = _cum.last - prog;
    if (_maxProgress != null && prog < _maxProgress! - 30) {
      _backwards++;
    } else { _backwards = 0; _maxProgress = max(_maxProgress ?? prog, prog); }
    if (_backwards >= 3) return AlertResult(null, remaining, 'Travelling away from destination');
    int? fire;
    for (var i = cfg.thresholds.length - 1; i >= 0; i--) {
      if (remaining <= cfg.thresholds[i] && !_fired.contains(i)) { fire = i; break; }
    }
    if (fire != null) { for (var j = 0; j <= fire; j++) { _fired.add(j); } }
    return AlertResult(fire, remaining, 'On route');
  }
}
