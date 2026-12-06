import 'package:flutter/services.dart';

/// Landscape lock (spec "Screens"). The manifest also sets
/// `android:screenOrientation="sensorLandscape"`.
const List<DeviceOrientation> appOrientations = [
  DeviceOrientation.landscapeLeft,
  DeviceOrientation.landscapeRight,
];

Future<void> lockLandscape() =>
    SystemChrome.setPreferredOrientations(appOrientations);
