import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:studio_core/studio_core.dart';

import 'app/app_config.dart';
import 'app/strings.dart';
import 'app/studio_app.dart';
import 'features/core/app_controller.dart';
import 'features/core/platform_services.dart';
import 'features/core/services.dart';
import 'features/questions/question.dart';
import 'features/stories/story_card.dart';
import 'features/stories/story_store.dart';

/// Credits the bundled Noto fonts (SIL OFL 1.1) on the licence page.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (pkg, file) in const [
      ('Noto Sans', 'assets/fonts/OFL-NotoSans.txt'),
      ('Noto Sans Devanagari', 'assets/fonts/OFL-NotoSansDevanagari.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        pkg,
      ], await rootBundle.loadString(file));
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerStudioLicenses();
  registerFontLicenses();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final services = StudioServices.production(
    privacyPolicyUrl: AppConfig.privacyPolicyUrl,
    maxAdContentRating: AppConfig.maxAdContentRating,
  );
  // Local only (assets, prefs, app-private dirs): no network before the UI.
  final bank = await QuestionBank.load(rootBundle);
  final controller = await AppController.load(
    bank: bank,
    deviceLang: AppLang.fromCode(
      WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    ),
  );
  final deps = AppDeps(
    stories: StoryStore(await getApplicationSupportDirectory()),
    recorder: RecordVoiceRecorder(),
    player: AudioStoryPlayer(),
    speaker: TtsQuestionSpeaker(),
    mic: ChannelMicPermission(),
    notifications: ChannelNotificationPermission(),
    reminders: ChannelReminderScheduler(),
    sharer: SharePlusSharer(),
    cards: const CanvasCardRenderer(),
    screenAwake: WakelockScreenAwake(),
    cacheDir: await getTemporaryDirectory(),
  );
  // Consent is gathered in the background; ads stay off until bootstrap
  // finishes and consent allows them.
  runApp(StudioApp(services: services, controller: controller, deps: deps));
  await StudioBootstrap(services).run();
}
