// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aajTitle => 'Today · Aaj';

  @override
  String get today => 'Today';

  @override
  String get tabAaj => 'Today';

  @override
  String get tabVendors => 'Vendors';

  @override
  String get tabHisaab => 'Bill check';

  @override
  String get tabSettings => 'Settings';

  @override
  String get away => 'Away';

  @override
  String get awayTitle => 'Going away';

  @override
  String get awayHint =>
      'Pause the ticked vendors for every day in these dates.';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get mark => 'Mark';

  @override
  String get came => 'Came';

  @override
  String get asUsual => 'As usual';

  @override
  String get changed => 'Changed';

  @override
  String get didntCome => 'Didn\'t come';

  @override
  String get leave => 'Leave';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get saved => 'Saved';

  @override
  String get undo => 'Undo';

  @override
  String get noVendors => 'No vendors yet. Add milk, paper, help and others.';

  @override
  String get addVendor => 'Add vendor';

  @override
  String get addVendorsTitle => 'Add vendors';

  @override
  String get addVendorsHint =>
      'Tap a service to add it. You can change everything later.';

  @override
  String addedVendors(int count) {
    return 'Added: $count';
  }

  @override
  String get addOneVendor => 'Add at least one vendor';

  @override
  String get done => 'Done';

  @override
  String get newVendor => 'New vendor';

  @override
  String get editVendor => 'Edit vendor';

  @override
  String get fieldName => 'Name or label';

  @override
  String get fieldShape => 'How is it counted?';

  @override
  String get shapeQuantity => 'Quantity a day';

  @override
  String get shapeCount => 'Count per visit';

  @override
  String get shapePresence => 'Present or not';

  @override
  String get fieldUsual => 'Usual a day';

  @override
  String get fieldUnit => 'Unit (L, kg, pcs)';

  @override
  String get fieldRateUnit => 'Rate ₹ per unit';

  @override
  String get fieldRateMonthly => 'Monthly amount ₹';

  @override
  String get fieldFreeLeaves => 'Free leave days a month';

  @override
  String get fieldNoDeduction => 'No deduction for leave';

  @override
  String get fieldNote => 'Short note (optional)';

  @override
  String get fieldNoteHelper => 'For example: comes before 7';

  @override
  String get enterName => 'Enter a name';

  @override
  String get enterNumber => 'Enter a number';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get perMonth => 'month';

  @override
  String freeLeavesShort(String n) {
    return '$n free leave';
  }

  @override
  String get rateFromDate => 'Rate from date';

  @override
  String get monthView => 'Month';

  @override
  String get deleteVendor => 'Delete vendor';

  @override
  String deleteVendorTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteVendorBody =>
      'Its register, rates and settled months are deleted from this phone.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get registerTotal => 'Register total';

  @override
  String usualAndChanged(String usual, String changed) {
    return 'Usual days: $usual · Changed days: $changed';
  }

  @override
  String get hisaabTitle => 'Bill check';

  @override
  String get hisaabHint =>
      'At month end, pick a vendor and type the amount they ask.';

  @override
  String monthsSettled(String n) {
    return 'Months settled in a row: $n';
  }

  @override
  String get settled => 'Settled';

  @override
  String get hisaabCheckTitle => 'Bill check';

  @override
  String get vendorAsks => 'Vendor asks ₹';

  @override
  String get difference => 'Difference';

  @override
  String get matches => 'Matches the register ✓';

  @override
  String get vendorAsksMore => 'The vendor asks more than the register.';

  @override
  String get vendorAsksLess => 'The vendor asks less than the register.';

  @override
  String get hintAllUsual => 'Vendor counted every day as usual.';

  @override
  String hintSingleRate(String rate) {
    return 'Vendor used $rate for the whole month.';
  }

  @override
  String get daysThatExplain => 'Days that explain it';

  @override
  String get noChangedDays => 'Every day was as usual.';

  @override
  String lineChanged(String qty) {
    return 'Changed to $qty';
  }

  @override
  String lineRate(String oldRate, String newRate) {
    return 'Rate $oldRate → $newRate';
  }

  @override
  String get freeLeave => 'free';

  @override
  String get settle => 'Settle';

  @override
  String get cardTitle => 'Hisaab card';

  @override
  String get paidLabel => 'Paid ✓ label';

  @override
  String get paidLabelHint => 'Only a note for you on the card.';

  @override
  String get share => 'Share';

  @override
  String get shareFailed => 'Could not share. Please try again.';

  @override
  String get language => 'Language';

  @override
  String get hindiNumerals => 'Hindi numerals';

  @override
  String get hindiNumeralsHint => 'Show १२३ instead of 123';

  @override
  String get reminder => 'Daily reminder';

  @override
  String get reminderHint => 'Off unless you turn it on';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderExplainTitle => 'Daily reminder';

  @override
  String get reminderDenied => 'Notifications are not allowed, so no reminder.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get householdName => 'Household name';

  @override
  String get householdHelper => 'Optional. Shown only on the Hisaab card.';

  @override
  String get yearPdf => 'Make the year PDF';

  @override
  String get yearPdfWithAd => 'Watch an ad to make the year PDF';

  @override
  String yearPdfHint(String year) {
    return 'One page per vendor for $year';
  }

  @override
  String get adFailedTitle => 'The ad did not load';

  @override
  String get adFailedBody => 'Try again, or make the PDF now.';

  @override
  String get retry => 'Try again';

  @override
  String get makeWithoutAd => 'Make PDF now';

  @override
  String get deleteMonth => 'Delete a month';

  @override
  String get deleteMonthBody =>
      'All marks and settlements of this month are deleted for every vendor.';

  @override
  String get deleteAll => 'Delete everything';

  @override
  String get deleteAllBody =>
      'All vendors, marks, rates and settled months are deleted from this phone.';

  @override
  String get privacyLine =>
      'No account, no login. We never receive your register.';

  @override
  String get credits => 'Credits';

  @override
  String get creditsBody =>
      'Hindi font: Noto Sans Devanagari by the Noto Project Authors, SIL Open Font License 1.1. Icons: Material Icons by Google (CC BY 4.0) and original studio drawings. Full licence texts are under Open-source licences.';

  @override
  String get watchAd => 'Watch ad';

  @override
  String get notNow => 'Not now';

  @override
  String get offerTitle => 'Year PDF';

  @override
  String offerBody(String year) {
    return 'Watch a short ad to make your $year PDF. One page per vendor.';
  }

  @override
  String get loadingAd => 'Loading ad…';
}
