// The method channel behind share intake (ACTION_SEND text/plain) and the
// share sheet. MainActivity.kt answers these calls on Android.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/share/share_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('hook_across/share');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('takePendingText and shareText use the channel', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'takePendingText' => 'ch 3, 2 tr',
        'shareText' => true,
        _ => null,
      };
    });
    final share = PlatformShareChannel();
    expect(await share.takePendingText(), 'ch 3, 2 tr');
    expect(await share.shareText('ch 3, 2 dc'), isTrue);
    expect(calls.map((c) => c.method), ['takePendingText', 'shareText']);
    expect(calls.last.arguments, 'ch 3, 2 dc');
  });

  test('native "sharedTextReady" is surfaced as an event', () async {
    final share = PlatformShareChannel();
    final got = Completer<void>();
    final sub = share.pendingTextReady.listen((_) => got.complete());
    await messenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('sharedTextReady'),
      ),
      (_) {},
    );
    await got.future.timeout(const Duration(seconds: 1));
    await sub.cancel();
  });

  test(
    'no platform (tests, other OS): null and false, never a crash',
    () async {
      final share = PlatformShareChannel();
      expect(await share.takePendingText(), isNull);
      expect(await share.shareText('x'), isFalse);
    },
  );

  test('platform errors are swallowed', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'boom');
    });
    final share = PlatformShareChannel();
    expect(await share.takePendingText(), isNull);
    expect(await share.shareText('x'), isFalse);
  });
}
