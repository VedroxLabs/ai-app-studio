import 'package:flutter/services.dart';

/// Soup Count is portrait-only (one-hand use at the sink). The manifest also
/// sets `android:screenOrientation="portrait"`. Android 16+ ignores the lock
/// on displays >= 600 dp wide; the layouts are plain lists and still fit.
const List<DeviceOrientation> appOrientations = [DeviceOrientation.portraitUp];

Future<void> lockPortrait() =>
    SystemChrome.setPreferredOrientations(appOrientations);
