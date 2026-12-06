import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roz_ek_sawal/app/app_config.dart';
import 'package:roz_ek_sawal/app/strings.dart';
import 'package:roz_ek_sawal/theme/bv_palette.dart';

/// Source text of the strings file without comments.
String stringsSource() =>
    File('lib/app/strings.dart')
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');

double luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final la = luminance(a), lb = luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('copy and name [U1, U2, U5, SC-13]', () {
    test(
      'title and launcher label are Roz Ek Sawal (EN + HI), without "Story"',
      () {
        expect(AppConfig.appName, 'Roz Ek Sawal');
        expect(Strings.appName, 'Roz Ek Sawal');
        expect(AppConfig.appName.toLowerCase(), isNot(contains('story')));
        final manifest = File('android/app/src/main/AndroidManifest.xml')
            .readAsStringSync();
        expect(manifest, contains('android:label="@string/app_name"'));
        String label(String dir) =>
            File('android/app/src/main/res/$dir/strings.xml')
                .readAsStringSync();
        expect(label('values'), contains('>Roz Ek Sawal</string>'));
        expect(label('values-hi'), contains('>रोज़ एक सवाल</string>'));
        expect(const Strings(AppLang.hi).appTitle, 'रोज़ एक सवाल');
      },
    );

    test('no banned words in any user-facing string', () {
      final src = stringsSource();
      for (final word in [
        'dementia',
        'alzheimer',
        'memory loss',
        'memory care',
        'cognitive',
        'brain',
        'therapy',
        'secure',
        'encrypted',
        'whatsapp',
        'bedtime',
        'kids',
      ]) {
        expect(src.toLowerCase(), isNot(contains(word)), reason: word);
      }
      expect(src, isNot(matches(RegExp(r'\bAI\b'))));
    });

    test('the privacy line is present, word for word', () {
      expect(
        const Strings(AppLang.en).privacyLine,
        'Recordings stay on your phone until you choose to send them.',
      );
    });

    test('SC-7 backup wording', () {
      expect(
        const Strings(AppLang.en).backupNote,
        'Stories are kept only on this phone. Use Send all to keep a copy with your family.',
      );
    });

    test('notification text is the generic line only [SC-9]', () {
      expect(
        const Strings(AppLang.en).notificationBody,
        "Today's question is waiting",
      );
    });

    test('mic explanation wording [SC-2]', () {
      expect(
        const Strings(AppLang.en).micExplainBody,
        'Roz Ek Sawal uses the microphone only while you are recording an '
        'answer. Your recordings are saved on this phone. Nothing is sent '
        'anywhere unless you tap Send.',
      );
    });

    test('every visible string differs per language (both translated)', () {
      const e = Strings(AppLang.en), h = Strings(AppLang.hi);
      final pairs = [
        (e.speak, h.speak),
        (e.listen, h.listen),
        (e.send, h.send),
        (e.stop, h.stop),
        (e.myStories, h.myStories),
        (e.saved, h.saved),
        (e.anotherQuestion, h.anotherQuestion),
        (e.privacyLine, h.privacyLine),
        (e.backupNote, h.backupNote),
        (e.micExplainBody, h.micExplainBody),
        (e.micDeclinedBody, h.micDeclinedBody),
        (e.deleteAll, h.deleteAll),
        (e.notificationBody, h.notificationBody),
        (e.recordingBanner, h.recordingBanner),
        (e.sendAll, h.sendAll),
        (e.settings, h.settings),
        (e.start, h.start),
      ];
      final devanagari = RegExp('[ऀ-ॿ]');
      for (final (en, hi) in pairs) {
        expect(en, isNot(hi));
        expect(hi, matches(devanagari), reason: en);
      }
    });

    test('dates in both languages', () {
      final d = DateTime(2026, 12, 7);
      expect(const Strings(AppLang.en).formatDate(d), '7 December 2026');
      expect(const Strings(AppLang.hi).formatDate(d), '7 दिसंबर 2026');
      expect(const Strings(AppLang.en).formatTime(18, 5), '6:05 PM');
    });
  });

  group('contrast from theme tokens (WCAG)', () {
    test('text pairs are AAA (>= 7:1)', () {
      expect(
        contrast(BvPalette.deepMaroon, BvPalette.warmIvory),
        greaterThanOrEqualTo(7),
      );
      expect(
        contrast(BvPalette.warmBrown, BvPalette.warmIvory),
        greaterThanOrEqualTo(7),
      );
      expect(
        contrast(BvPalette.onMaroon, BvPalette.deepMaroon),
        greaterThanOrEqualTo(7),
      );
      expect(
        contrast(BvPalette.warmIvory, BvPalette.recording),
        greaterThanOrEqualTo(7),
      );
    });

    test('record button label: AAA large text (>= 4.5:1 at >= 24 sp bold)', () {
      expect(
        contrast(BvPalette.deepMaroon, BvPalette.marigold),
        greaterThanOrEqualTo(4.5),
      );
    });
  });
}
