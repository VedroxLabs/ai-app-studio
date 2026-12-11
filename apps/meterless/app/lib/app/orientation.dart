import 'package:flutter/services.dart';

/// Portrait lock (spec "Data"). The manifest also sets
/// `android:screenOrientation="portrait"`.
const List<DeviceOrientation> appOrientations = [DeviceOrientation.portraitUp];

Future<void> lockPortrait() =>
    SystemChrome.setPreferredOrientations(appOrientations);
