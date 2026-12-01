import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/studio_core.dart';

void main() {
  late DateTime now;
  late InterstitialPacer pacer;

  setUp(() {
    now = DateTime(2026, 1, 1, 12);
    pacer = InterstitialPacer(clock: () => now, maxPerSession: 2)
      ..startSession();
  });

  test('first session: no interstitial before 90 s of real use', () {
    expect(pacer.canShow(isFirstSession: true), isFalse);
    now = now.add(const Duration(seconds: 89));
    expect(pacer.canShow(isFirstSession: true), isFalse);
    now = now.add(const Duration(seconds: 1));
    expect(pacer.canShow(isFirstSession: true), isTrue);
  });

  test('returning session may show at the first natural break', () {
    expect(pacer.canShow(isFirstSession: false), isTrue);
  });

  test('enforces a 90 s gap between interstitials', () {
    pacer.recordShown();
    now = now.add(const Duration(seconds: 60));
    expect(pacer.canShow(isFirstSession: false), isFalse);
    now = now.add(const Duration(seconds: 30));
    expect(pacer.canShow(isFirstSession: false), isTrue);
  });

  test('caps interstitials per session', () {
    pacer.recordShown();
    now = now.add(const Duration(minutes: 5));
    pacer.recordShown();
    now = now.add(const Duration(minutes: 5));
    expect(pacer.canShow(isFirstSession: false), isFalse);
    pacer.startSession();
    expect(pacer.canShow(isFirstSession: false), isTrue);
  });
}
