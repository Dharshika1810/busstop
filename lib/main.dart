import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try { await Firebase.initializeApp(); } catch (_) {} // OSM fallback works without Firebase
  runApp(MaterialApp(title: 'BusStop', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true), home: const Splash()));
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override State<Splash> createState() => _Sp();
}
class _Sp extends State<Splash> {
  @override void initState() { super.initState(); _go(); }
  Future<void> _go() async {
    final p = await SharedPreferences.getInstance();
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    final seen = p.getBool('seen') ?? false;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => seen ? const HomeScreen() : const Onboarding()));
  }
  @override Widget build(BuildContext c) => const Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.directions_bus, size: 90, color: Colors.indigo), Text('BusStop', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)), Text('Smart Bus Stop Navigation')])));
}

class Onboarding extends StatelessWidget {
  const Onboarding({super.key});
  @override Widget build(BuildContext c) => Scaffold(body: SafeArea(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Icon(Icons.notifications_active, size: 90, color: Colors.indigo), const SizedBox(height: 20),
    const Text('Never miss your bus stop', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
    const Text('Pick your destination, start the journey, and BusStop will announce it before you arrive. Allow location "all the time" and notifications for alerts with the screen off.', textAlign: TextAlign.center),
    const SizedBox(height: 32),
    FilledButton(onPressed: () async {
      (await SharedPreferences.getInstance()).setBool('seen', true);
      if (c.mounted) Navigator.pushReplacement(c, MaterialPageRoute(builder: (_) => const HomeScreen()));
    }, child: const Text('Get Started'))]))));
}
