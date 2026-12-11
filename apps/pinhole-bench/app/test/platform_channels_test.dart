// Screen-on and vibration go through MainActivity's method channel.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinhole_bench/features/platform/device.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keepOn and vibrate use needle_hour/screen', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PlatformScreenAwake.channel, (c) async {
          calls.add(c);
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(PlatformScreenAwake.channel, null),
    );
    await const PlatformScreenAwake().keepOn(true);
    await const PlatformScreenAwake().keepOn(false);
    await const SystemHaptics().cue();
    expect(calls.map((c) => '${c.method} ${c.arguments}'), [
      'keepOn true',
      'keepOn false',
      'vibrate 400',
    ]);
  });

  test('without the channel nothing throws', () async {
    await const PlatformScreenAwake().keepOn(true);
    await const SystemHaptics().cue();
  });
}
