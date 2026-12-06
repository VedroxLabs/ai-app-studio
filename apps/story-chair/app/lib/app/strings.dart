import 'package:flutter/widgets.dart';

import '../features/core/app_scope.dart';

/// The two app languages. Hindi is used when the device language is `hi`.
enum AppLang {
  en('en', 'en-IN'),
  hi('hi', 'hi-IN');

  const AppLang(this.code, this.ttsCode);

  final String code;

  /// Language tag handed to the system TTS engine.
  final String ttsCode;

  Locale get locale => Locale(code);

  static AppLang fromCode(String? code) => code == 'hi' ? hi : en;
}

/// All user-facing strings, in English and Hindi, in one place so ASO can
/// localise later. Every getter holds both languages side by side, so a
/// missing translation is a compile error.
///
/// Copy rules [SC-13, U2, U5]: none of the banned words (health claims, AI,
/// secure/encrypted, messenger brands, bedtime, kids) may appear here; the
/// test `strings_test.dart` scans for them.
class Strings {
  const Strings(this.lang);

  final AppLang lang;

  static Strings of(BuildContext context) => Strings(AppScope.of(context).lang);

  String _p(String en, String hi) => lang == AppLang.hi ? hi : en;

  // App identity.
  static const String appName = 'Roz Ek Sawal';
  String get appTitle => _p(appName, 'रोज़ एक सवाल');

  /// Required privacy claim [SC-13], exact wording in English.
  String get privacyLine => _p(
    'Recordings stay on your phone until you choose to send them.',
    'रिकॉर्डिंग आपके फ़ोन में ही रहती हैं, जब तक आप उन्हें ख़ुद न भेजें।',
  );

  /// Backup note [SC-7], shown in Settings and the My Stories empty state.
  String get backupNote => _p(
    'Stories are kept only on this phone. Use Send all to keep a copy with your family.',
    'कहानियाँ सिर्फ़ इसी फ़ोन में रखी जाती हैं। परिवार के पास एक कॉपी रखने के लिए "सब भेजें" का इस्तेमाल करें।',
  );

  // Common.
  String get back => _p('Back', 'वापस');
  String get cancel => _p('Cancel', 'रद्द करें');
  String get save => _p('Save', 'सहेजें');
  String get delete => _p('Delete', 'मिटाएँ');
  String get done => _p('Done', 'हो गया');
  String get ok => _p('OK', 'ठीक है');
  String get edit => _p('Edit', 'बदलें');
  String get on => _p('On', 'चालू');
  String get off => _p('Off', 'बंद');

  // 1. Language.
  String get languageTitle => 'भाषा चुनें · Choose your language';
  String get hindiButton => 'हिन्दी';
  String get englishButton => 'English';

  // 2. Setup.
  String get setupTitle => _p('Getting ready', 'तैयारी');
  String get setupIntro => _p(
    'A family member can set this up. Everything here is optional.',
    'परिवार का कोई सदस्य यह तैयार कर सकता है। यहाँ सब कुछ अपनी मर्ज़ी से है।',
  );
  String get nameLabel => _p(
    'Storyteller\'s first name (optional)',
    'कहने वाले का पहला नाम (ज़रूरी नहीं)',
  );
  String get nameHint => _p(
    'Shown only on the picture card',
    'सिर्फ़ तस्वीर वाले कार्ड पर दिखेगा',
  );
  String get decksTitle => _p('Question topics', 'सवालों के विषय');
  String get ownQuestionsButton =>
      _p('Add your own questions', 'अपने सवाल जोड़ें');
  String get reminderTitle =>
      _p('Daily reminder', 'रोज़ की याद दिलाने वाली सूचना');
  String get reminderOff => _p('Reminder is off', 'सूचना बंद है');
  String reminderAt(String time) =>
      _p('Reminder every day at $time', 'हर दिन $time बजे सूचना');
  String get setReminder => _p('Set a reminder time', 'सूचना का समय चुनें');
  String get turnReminderOff => _p('Turn reminder off', 'सूचना बंद करें');
  String get start => _p('Start', 'शुरू करें');

  // Reminder permission explanation [SC-9].
  String get notifyExplainTitle => _p('A daily reminder', 'रोज़ की सूचना');
  String get notifyExplainBody => _p(
    'Roz Ek Sawal will show one short notice a day: "Today\'s question is waiting". Your phone will now ask if notifications are allowed.',
    '"रोज़ एक सवाल" दिन में एक बार छोटी सूचना दिखाएगा: "आज का सवाल आपका इंतज़ार कर रहा है"। अब आपका फ़ोन सूचनाओं की अनुमति पूछेगा।',
  );
  String get notifyDenied => _p(
    'Notifications are not allowed, so the reminder stays off.',
    'सूचनाओं की अनुमति नहीं है, इसलिए सूचना बंद रहेगी।',
  );
  String get continueLabel => _p('Continue', 'आगे बढ़ें');
  String get notNow => _p('Not now', 'अभी नहीं');

  /// Notification text [SC-9]: generic only, never story content.
  String get notificationBody =>
      _p('Today\'s question is waiting', 'आज का सवाल आपका इंतज़ार कर रहा है');

  // 3. Today.
  String get todayHeading => _p('Today\'s question', 'आज का सवाल');
  String get listen => _p('Listen', 'सुनें');
  String get speak => _p('Speak', 'बोलें');
  String get anotherQuestion => _p('Another question', 'दूसरा सवाल');
  String get myStories => _p('My Stories', 'मेरी कहानियाँ');
  String get settings => _p('Settings', 'सेटिंग');
  String get answeredToday => _p(
    'Answered today ✓ You can speak again, or try another question.',
    'आज जवाब दे दिया ✓ आप फिर से बोल सकते हैं, या दूसरा सवाल ले सकते हैं।',
  );
  String get loadError => _p(
    'The questions could not be opened. Please close the app and open it again.',
    'सवाल नहीं खुल पाए। कृपया ऐप बंद करके फिर से खोलें।',
  );
  String get noQuestions => _p(
    'Choose at least one topic in Settings.',
    'सेटिंग में कम से कम एक विषय चुनें।',
  );

  // 4. Mic explanation [SC-2].
  String get micExplainTitle => _p('Before you speak', 'बोलने से पहले');
  String get micExplainBody => _p(
    'Roz Ek Sawal uses the microphone only while you are recording an answer. Your recordings are saved on this phone. Nothing is sent anywhere unless you tap Send.',
    '"रोज़ एक सवाल" माइक्रोफ़ोन का इस्तेमाल सिर्फ़ तभी करता है जब आप जवाब रिकॉर्ड कर रहे हों। आपकी रिकॉर्डिंग इसी फ़ोन में सहेजी जाती हैं। जब तक आप "भेजें" न दबाएँ, कुछ भी कहीं नहीं भेजा जाता।',
  );

  // 5. Recording [SC-3].
  String get recordingBanner => _p('● Recording', '● रिकॉर्डिंग हो रही है');
  String get stop => _p('Stop', 'रोकें');
  String elapsed(String time) => _p('Time: $time', 'समय: $time');
  String secondsLeft(int s) => _p(
    '$s seconds left in this recording',
    'इस रिकॉर्डिंग में $s सेकंड बाकी',
  );
  String get recordFailed => _p(
    'The recording could not start. Please try again.',
    'रिकॉर्डिंग शुरू नहीं हो पाई। कृपया फिर से कोशिश करें।',
  );

  // 6. Saved.
  String get saved => _p('Saved ✓', 'सहेज लिया ✓');
  String get play => _p('Play', 'चलाएँ');
  String get stopPlaying => _p('Stop playing', 'चलाना रोकें');
  String get send => _p('Send', 'भेजें');
  String get recordAgain => _p('Record again', 'फिर से रिकॉर्ड करें');
  String get autoStoppedLeft => _p(
    'The recording stopped and was saved because you left the app.',
    'आप ऐप से बाहर गए, इसलिए रिकॉर्डिंग रुक गई और सहेज ली गई।',
  );
  String get autoStoppedInterrupted => _p(
    'The recording stopped and was saved because another sound or a call started.',
    'कोई दूसरी आवाज़ या कॉल आई, इसलिए रिकॉर्डिंग रुक गई और सहेज ली गई।',
  );
  String get autoStoppedCap => _p(
    'The recording reached 15 minutes, so it stopped and was saved.',
    'रिकॉर्डिंग 15 मिनट की हो गई, इसलिए रुक गई और सहेज ली गई।',
  );
  String get sendFailed => _p(
    'Sending could not start. Please try again.',
    'भेजना शुरू नहीं हो पाया। कृपया फिर से कोशिश करें।',
  );

  // 7. Mic declined [SC-4].
  String get micDeclinedTitle => _p('Microphone is off', 'माइक्रोफ़ोन बंद है');
  String get micDeclinedBody => _p(
    'To record an answer, allow the microphone for Roz Ek Sawal in your phone settings. You can still read questions, play and send your saved stories.',
    'जवाब रिकॉर्ड करने के लिए फ़ोन की सेटिंग में "रोज़ एक सवाल" को माइक्रोफ़ोन की अनुमति दें। आप फिर भी सवाल पढ़ सकते हैं और सहेजी गई कहानियाँ चला और भेज सकते हैं।',
  );
  String get openSettings => _p('Open settings', 'सेटिंग खोलें');

  // 8. My Stories.
  String get sendAll => _p('Send all', 'सब भेजें');
  String get preparing =>
      _p('Preparing your stories…', 'आपकी कहानियाँ तैयार हो रही हैं…');
  String get deleteStoryTitle => _p('Delete this story?', 'यह कहानी मिटाएँ?');
  String get deleteStoryBody => _p(
    'The recording will be removed from this phone. This cannot be undone.',
    'रिकॉर्डिंग इस फ़ोन से हट जाएगी। इसे वापस नहीं लाया जा सकता।',
  );
  String get storyDeleted => _p('Story deleted.', 'कहानी मिटा दी गई।');

  // 9. Settings.
  String get languageSetting => _p('Language', 'भाषा');
  String get autoRead =>
      _p('Read the question aloud automatically', 'सवाल अपने आप पढ़कर सुनाएँ');
  String get includeCard => _p(
    'Send a picture card with each recording',
    'हर रिकॉर्डिंग के साथ तस्वीर वाला कार्ड भेजें',
  );
  String get ownQuestionsTitle => _p('Your own questions', 'आपके अपने सवाल');
  String get ownQuestionsIntro => _p(
    'Questions you add here come first, one a day.',
    'यहाँ जोड़े गए सवाल पहले आएँगे, रोज़ एक।',
  );
  String get addQuestion => _p('Add a question', 'सवाल जोड़ें');
  String get questionLabel => _p('Question', 'सवाल');
  String get noOwnQuestions =>
      _p('No questions added yet.', 'अभी कोई सवाल नहीं जोड़ा गया।');
  String get deleteAll =>
      _p('Delete all my recordings', 'मेरी सारी रिकॉर्डिंग मिटाएँ');
  String get deleteAllTitle =>
      _p('Delete all recordings?', 'सारी रिकॉर्डिंग मिटाएँ?');
  String get deleteAllBody => _p(
    'Every recording and picture card will be removed from this phone. Stories you already sent stay with the people you sent them to. This cannot be undone.',
    'हर रिकॉर्डिंग और तस्वीर वाला कार्ड इस फ़ोन से हट जाएगा। जो कहानियाँ आप भेज चुके हैं, वे उनके पास रहेंगी जिन्हें भेजी थीं। इसे वापस नहीं लाया जा सकता।',
  );
  String get allDeleted =>
      _p('All recordings deleted.', 'सारी रिकॉर्डिंग मिटा दी गईं।');
  String get aboutTitle => _p('About', 'जानकारी');
  String get credits => _p(
    'Fonts: Noto Sans and Noto Sans Devanagari (SIL Open Font License). Questions, icon and art are original to Roz Ek Sawal.',
    'फ़ॉन्ट: Noto Sans और Noto Sans Devanagari (SIL Open Font License)। सवाल, आइकन और चित्र "रोज़ एक सवाल" के अपने हैं।',
  );

  // Story card.
  String get cardHeading => 'आज का सवाल · Today\'s question';

  // Decks.
  String deckName(String deck) => switch (deck) {
    'childhood' => _p('Childhood home', 'बचपन का घर'),
    'school' => _p('School days', 'स्कूल के दिन'),
    'work' => _p('Work life', 'काम-काज'),
    'weddings' => _p('Weddings and customs', 'शादियाँ और रीति-रिवाज'),
    'festivals' => _p('Festivals', 'त्योहार'),
    'food' => _p('Food and kitchen', 'खाना और रसोई'),
    'music' => _p('Music and radio days', 'संगीत और रेडियो के दिन'),
    'places' => _p('Places and journeys', 'जगहें और यात्राएँ'),
    'lessons' => _p('Lessons for the family', 'परिवार के लिए सीख'),
    'own' => _p('Your own questions', 'आपके अपने सवाल'),
    _ => deck,
  };

  // Dates.
  String formatDate(DateTime d) {
    const en = [
      'January', 'February', 'March', 'April', 'May', 'June', //
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    const hi = [
      'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून', //
      'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर',
    ];
    final month = (lang == AppLang.hi ? hi : en)[d.month - 1];
    return '${d.day} $month ${d.year}';
  }

  String formatTime(int hour, int minute) {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    final am = hour < 12;
    final hiPart = switch (hour) {
      < 4 => 'रात',
      < 12 => 'सुबह',
      < 16 => 'दोपहर',
      < 20 => 'शाम',
      _ => 'रात',
    };
    return _p('$h12:$mm ${am ? 'AM' : 'PM'}', '$hiPart $h12:$mm');
  }
}

/// mm:ss for the recording timer.
String formatClock(Duration d) {
  final m = d.inMinutes.toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
