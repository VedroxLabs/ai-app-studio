// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get aajTitle => 'आज';

  @override
  String get today => 'आज';

  @override
  String get tabAaj => 'आज';

  @override
  String get tabVendors => 'वेंडर';

  @override
  String get tabHisaab => 'हिसाब';

  @override
  String get tabSettings => 'सेटिंग';

  @override
  String get away => 'बाहर जा रहे हैं';

  @override
  String get awayTitle => 'बाहर जा रहे हैं';

  @override
  String get awayHint =>
      'इन तारीख़ों में टिक किए वेंडर हर दिन छुट्टी पर रहेंगे।';

  @override
  String get from => 'से';

  @override
  String get to => 'तक';

  @override
  String get mark => 'मार्क करें';

  @override
  String get came => 'आया';

  @override
  String get asUsual => 'रोज़ जैसा';

  @override
  String get changed => 'बदला';

  @override
  String get didntCome => 'नहीं आया';

  @override
  String get leave => 'छुट्टी';

  @override
  String get less => 'कम';

  @override
  String get more => 'ज़्यादा';

  @override
  String get saved => 'लिख लिया';

  @override
  String get undo => 'वापस';

  @override
  String get noVendors => 'अभी कोई वेंडर नहीं। दूध, अख़बार, बाई वग़ैरह जोड़ें।';

  @override
  String get addVendor => 'वेंडर जोड़ें';

  @override
  String get addVendorsTitle => 'वेंडर जोड़ें';

  @override
  String get addVendorsHint =>
      'सेवा पर टैप करके जोड़ें। बाद में सब बदल सकते हैं।';

  @override
  String addedVendors(int count) {
    return 'जोड़े गए: $count';
  }

  @override
  String get addOneVendor => 'कम से कम एक वेंडर जोड़ें';

  @override
  String get done => 'हो गया';

  @override
  String get newVendor => 'नया वेंडर';

  @override
  String get editVendor => 'वेंडर बदलें';

  @override
  String get fieldName => 'नाम या पहचान';

  @override
  String get fieldShape => 'हिसाब कैसे?';

  @override
  String get shapeQuantity => 'रोज़ की मात्रा';

  @override
  String get shapeCount => 'हर बार गिनती';

  @override
  String get shapePresence => 'आया या नहीं';

  @override
  String get fieldUsual => 'रोज़ कितना';

  @override
  String get fieldUnit => 'इकाई (लीटर, किलो, नग)';

  @override
  String get fieldRateUnit => 'रेट ₹ प्रति इकाई';

  @override
  String get fieldRateMonthly => 'महीने की रकम ₹';

  @override
  String get fieldFreeLeaves => 'महीने में छुट्टियाँ (बिना कटौती)';

  @override
  String get fieldNoDeduction => 'छुट्टी पर कोई कटौती नहीं';

  @override
  String get fieldNote => 'छोटा नोट (ज़रूरी नहीं)';

  @override
  String get fieldNoteHelper => 'जैसे: 7 बजे से पहले आता है';

  @override
  String get enterName => 'नाम लिखें';

  @override
  String get enterNumber => 'संख्या लिखें';

  @override
  String get save => 'सेव करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'मिटाएँ';

  @override
  String get edit => 'बदलें';

  @override
  String get perMonth => 'महीना';

  @override
  String freeLeavesShort(String n) {
    return '$n छुट्टी माफ़';
  }

  @override
  String get rateFromDate => 'तारीख़ से नया रेट';

  @override
  String get monthView => 'महीना';

  @override
  String get deleteVendor => 'वेंडर मिटाएँ';

  @override
  String deleteVendorTitle(String name) {
    return '$name मिटाएँ?';
  }

  @override
  String get deleteVendorBody =>
      'इसका रजिस्टर, रेट और निपटाए महीने इस फ़ोन से मिट जाएँगे।';

  @override
  String get previousMonth => 'पिछला महीना';

  @override
  String get nextMonth => 'अगला महीना';

  @override
  String get registerTotal => 'रजिस्टर का जोड़';

  @override
  String usualAndChanged(String usual, String changed) {
    return 'रोज़ जैसे दिन: $usual · बदले दिन: $changed';
  }

  @override
  String get hisaabTitle => 'हिसाब';

  @override
  String get hisaabHint =>
      'महीने के आख़िर में वेंडर चुनें और उसकी माँगी रकम लिखें।';

  @override
  String monthsSettled(String n) {
    return 'लगातार निपटाए महीने: $n';
  }

  @override
  String get settled => 'निपटा';

  @override
  String get hisaabCheckTitle => 'हिसाब मिलाएँ';

  @override
  String get vendorAsks => 'वेंडर माँग रहा है ₹';

  @override
  String get difference => 'फ़र्क';

  @override
  String get matches => 'रजिस्टर से मिलता है ✓';

  @override
  String get vendorAsksMore => 'वेंडर रजिस्टर से ज़्यादा माँग रहा है।';

  @override
  String get vendorAsksLess => 'वेंडर रजिस्टर से कम माँग रहा है।';

  @override
  String get hintAllUsual => 'वेंडर ने हर दिन रोज़ जैसा गिना है।';

  @override
  String hintSingleRate(String rate) {
    return 'वेंडर ने पूरे महीने $rate का रेट लगाया है।';
  }

  @override
  String get daysThatExplain => 'ये दिन फ़र्क बताते हैं';

  @override
  String get noChangedDays => 'हर दिन रोज़ जैसा था।';

  @override
  String lineChanged(String qty) {
    return 'बदलकर $qty';
  }

  @override
  String lineRate(String oldRate, String newRate) {
    return 'रेट $oldRate → $newRate';
  }

  @override
  String get freeLeave => 'माफ़';

  @override
  String get settle => 'निपटाएँ';

  @override
  String get cardTitle => 'हिसाब कार्ड';

  @override
  String get paidLabel => 'Paid ✓ लेबल';

  @override
  String get paidLabelHint => 'सिर्फ़ कार्ड पर आपका निशान।';

  @override
  String get share => 'शेयर करें';

  @override
  String get shareFailed => 'शेयर नहीं हुआ। फिर से कोशिश करें।';

  @override
  String get language => 'भाषा';

  @override
  String get hindiNumerals => 'हिंदी अंक';

  @override
  String get hindiNumeralsHint => '123 की जगह १२३ दिखाएँ';

  @override
  String get reminder => 'रोज़ याद दिलाएँ';

  @override
  String get reminderHint => 'आप चालू करें तभी';

  @override
  String get reminderTime => 'याद दिलाने का समय';

  @override
  String get reminderExplainTitle => 'रोज़ याद दिलाएँ';

  @override
  String get reminderDenied =>
      'सूचना की अनुमति नहीं मिली, इसलिए याद नहीं दिलाएँगे।';

  @override
  String get continueLabel => 'आगे';

  @override
  String get householdName => 'घर का नाम';

  @override
  String get householdHelper => 'ज़रूरी नहीं। सिर्फ़ हिसाब कार्ड पर दिखेगा।';

  @override
  String get yearPdf => 'साल का PDF बनाएँ';

  @override
  String get yearPdfWithAd => 'विज्ञापन देखकर साल का PDF बनाएँ';

  @override
  String yearPdfHint(String year) {
    return '$year का हर वेंडर एक पेज पर';
  }

  @override
  String get adFailedTitle => 'विज्ञापन नहीं खुला';

  @override
  String get adFailedBody => 'फिर से कोशिश करें, या अभी PDF बनाएँ।';

  @override
  String get retry => 'फिर से';

  @override
  String get makeWithoutAd => 'अभी PDF बनाएँ';

  @override
  String get deleteMonth => 'एक महीना मिटाएँ';

  @override
  String get deleteMonthBody =>
      'इस महीने के सारे निशान और निपटारे हर वेंडर के लिए मिट जाएँगे।';

  @override
  String get deleteAll => 'सब कुछ मिटाएँ';

  @override
  String get deleteAllBody =>
      'सारे वेंडर, निशान, रेट और निपटाए महीने इस फ़ोन से मिट जाएँगे।';

  @override
  String get privacyLine =>
      'कोई अकाउंट नहीं, कोई लॉगिन नहीं। आपका रजिस्टर हमारे पास कभी नहीं आता।';

  @override
  String get credits => 'श्रेय';

  @override
  String get creditsBody =>
      'हिंदी फ़ॉन्ट: Noto Sans Devanagari (Noto Project Authors), SIL Open Font License 1.1। आइकन: Google के Material Icons (CC BY 4.0) और स्टूडियो के अपने चित्र। पूरे लाइसेंस टेक्स्ट Open-source licences में हैं।';

  @override
  String get watchAd => 'विज्ञापन देखें';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get offerTitle => 'साल का PDF';

  @override
  String offerBody(String year) {
    return 'एक छोटा विज्ञापन देखकर अपना $year का PDF बनाएँ। हर वेंडर एक पेज पर।';
  }

  @override
  String get loadingAd => 'विज्ञापन खुल रहा है…';
}
