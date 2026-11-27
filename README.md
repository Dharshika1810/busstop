# BusStop (core build)
## Run
1. `flutter create --org com.example --project-name busstop .` (generates android/ etc; keeps lib/ and pubspec.yaml - re-copy them if overwritten)
2. Merge android_snippets/AndroidManifest_permissions.xml into android/app/src/main/AndroidManifest.xml. Set minSdkVersion 23 in android/app/build.gradle.
3. `flutter pub get && flutter run`
## Firebase
Create project at console.firebase.google.com -> add Android app (package com.example.busstop) -> run `dart pub global activate flutterfire_cli && flutterfire configure` -> enable Firestore.
Collections: `bus_stops` (stop_id, stop_name, district, latitude, longitude, nearby_landmark, verification_status) and `bus_routes` (route_id, route_name, starting_point, destination, ordered_bus_stops[stop ids], route_direction).
## APK
`flutter build apk --release` -> build/app/outputs/flutter-apk/app-release.apk
## Limits
- OSM bus stop data is incomplete/unverified; stops are labelled osm_unverified until an admin verifies them.
- Alerts need an ordered route (bus_routes). Without route data the engine cannot avoid wrong-direction false alerts.
- Android battery optimisation may restrict background GPS on some phones.
## Flow
Splash > Onboarding > Home (search, nearby, recents) > Search / Map > Start Journey (alert dialog + voice) > Settings (alert distances + admin add stop).
## Testing
Real phone only. Test route-based: add stops in order to Firestore `bus_routes` (ordered_bus_stops = stop ids). Without route data the app uses a straight line and says so.
