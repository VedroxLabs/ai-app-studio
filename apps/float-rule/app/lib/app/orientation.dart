import 'package:flutter/services.dart';

/// Float Rule is portrait-only on phones: the chart, clue column and
/// Complete panel are laid out for a tall screen. The manifest also sets
/// `android:screenOrientation="portrait"`. (Android 16+ ignores the lock on
/// displays >= 600 dp wide, which have room for the portrait layout.)
const List<DeviceOrientation> appOrientations = [DeviceOrientation.portraitUp];

Future<void> lockPortrait() =>
    SystemChrome.setPreferredOrientations(appOrientations);
