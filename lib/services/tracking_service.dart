import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'alert_engine.dart';

class TrackingService {
  final _tts = FlutterTts();
  StreamSubscription<Position>? _sub;
  final status = StreamController<AlertResult>.broadcast();

  Future<void> init() async {
    await _tts.setLanguage('en-IN');
  }

  Future<String?> ensurePermissions() async {
    if (!await Geolocator.isLocationServiceEnabled()) return 'Please turn on GPS / location.';
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied) return 'Location permission denied.';
    if (p == LocationPermission.deniedForever) { await Geolocator.openAppSettings(); return 'Enable location in app settings.'; }
    return null;
  }

  Future<void> start(AlertEngine engine, String destName) async {
    await _sub?.cancel();
    _sub = Geolocator.getPositionStream(locationSettings: AndroidSettings(
      accuracy: LocationAccuracy.high, distanceFilter: 10,
      foregroundNotificationConfig: const ForegroundNotificationConfig(
        notificationTitle: 'BusStop journey active', notificationText: 'Tracking to your destination',
        enableWakeLock: true))).listen((pos) async {
      final r = engine.update(pos);
      status.add(r);
      if (r.level != null) {
        final m = r.level == 0 ? 'Your destination $destName is approaching. Please get ready.'
            : r.level == 1 ? 'Attention! $destName bus stop is nearby. Please prepare to get down.'
            : 'You are arriving at $destName now.';
        await _tts.speak(m);
      }
    }, onError: (e) => status.add(const AlertResult(null, null, 'GPS unavailable')));
  }

  Future<void> stop() async { await _sub?.cancel(); _sub = null; }
}
