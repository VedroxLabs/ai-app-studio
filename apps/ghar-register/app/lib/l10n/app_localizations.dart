import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @aajTitle.
  ///
  /// In en, this message translates to:
  /// **'Today · Aaj'**
  String get aajTitle;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tabAaj.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabAaj;

  /// No description provided for @tabVendors.
  ///
  /// In en, this message translates to:
  /// **'Vendors'**
  String get tabVendors;

  /// No description provided for @tabHisaab.
  ///
  /// In en, this message translates to:
  /// **'Bill check'**
  String get tabHisaab;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @away.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get away;

  /// No description provided for @awayTitle.
  ///
  /// In en, this message translates to:
  /// **'Going away'**
  String get awayTitle;

  /// No description provided for @awayHint.
  ///
  /// In en, this message translates to:
  /// **'Pause the ticked vendors for every day in these dates.'**
  String get awayHint;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @mark.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get mark;

  /// No description provided for @came.
  ///
  /// In en, this message translates to:
  /// **'Came'**
  String get came;

  /// No description provided for @asUsual.
  ///
  /// In en, this message translates to:
  /// **'As usual'**
  String get asUsual;

  /// No description provided for @changed.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get changed;

  /// No description provided for @didntCome.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t come'**
  String get didntCome;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @noVendors.
  ///
  /// In en, this message translates to:
  /// **'No vendors yet. Add milk, paper, help and others.'**
  String get noVendors;

  /// No description provided for @addVendor.
  ///
  /// In en, this message translates to:
  /// **'Add vendor'**
  String get addVendor;

  /// No description provided for @addVendorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add vendors'**
  String get addVendorsTitle;

  /// No description provided for @addVendorsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a service to add it. You can change everything later.'**
  String get addVendorsHint;

  /// No description provided for @addedVendors.
  ///
  /// In en, this message translates to:
  /// **'Added: {count}'**
  String addedVendors(int count);

  /// No description provided for @addOneVendor.
  ///
  /// In en, this message translates to:
  /// **'Add at least one vendor'**
  String get addOneVendor;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @newVendor.
  ///
  /// In en, this message translates to:
  /// **'New vendor'**
  String get newVendor;

  /// No description provided for @editVendor.
  ///
  /// In en, this message translates to:
  /// **'Edit vendor'**
  String get editVendor;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name or label'**
  String get fieldName;

  /// No description provided for @fieldShape.
  ///
  /// In en, this message translates to:
  /// **'How is it counted?'**
  String get fieldShape;

  /// No description provided for @shapeQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity a day'**
  String get shapeQuantity;

  /// No description provided for @shapeCount.
  ///
  /// In en, this message translates to:
  /// **'Count per visit'**
  String get shapeCount;

  /// No description provided for @shapePresence.
  ///
  /// In en, this message translates to:
  /// **'Present or not'**
  String get shapePresence;

  /// No description provided for @fieldUsual.
  ///
  /// In en, this message translates to:
  /// **'Usual a day'**
  String get fieldUsual;

  /// No description provided for @fieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit (L, kg, pcs)'**
  String get fieldUnit;

  /// No description provided for @fieldRateUnit.
  ///
  /// In en, this message translates to:
  /// **'Rate ₹ per unit'**
  String get fieldRateUnit;

  /// No description provided for @fieldRateMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly amount ₹'**
  String get fieldRateMonthly;

  /// No description provided for @fieldFreeLeaves.
  ///
  /// In en, this message translates to:
  /// **'Free leave days a month'**
  String get fieldFreeLeaves;

  /// No description provided for @fieldNoDeduction.
  ///
  /// In en, this message translates to:
  /// **'No deduction for leave'**
  String get fieldNoDeduction;

  /// No description provided for @fieldNote.
  ///
  /// In en, this message translates to:
  /// **'Short note (optional)'**
  String get fieldNote;

  /// No description provided for @fieldNoteHelper.
  ///
  /// In en, this message translates to:
  /// **'For example: comes before 7'**
  String get fieldNoteHelper;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get enterName;

  /// No description provided for @enterNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get enterNumber;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get perMonth;

  /// No description provided for @freeLeavesShort.
  ///
  /// In en, this message translates to:
  /// **'{n} free leave'**
  String freeLeavesShort(String n);

  /// No description provided for @rateFromDate.
  ///
  /// In en, this message translates to:
  /// **'Rate from date'**
  String get rateFromDate;

  /// No description provided for @monthView.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthView;

  /// No description provided for @deleteVendor.
  ///
  /// In en, this message translates to:
  /// **'Delete vendor'**
  String get deleteVendor;

  /// No description provided for @deleteVendorTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteVendorTitle(String name);

  /// No description provided for @deleteVendorBody.
  ///
  /// In en, this message translates to:
  /// **'Its register, rates and settled months are deleted from this phone.'**
  String get deleteVendorBody;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @registerTotal.
  ///
  /// In en, this message translates to:
  /// **'Register total'**
  String get registerTotal;

  /// No description provided for @usualAndChanged.
  ///
  /// In en, this message translates to:
  /// **'Usual days: {usual} · Changed days: {changed}'**
  String usualAndChanged(String usual, String changed);

  /// No description provided for @hisaabTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill check'**
  String get hisaabTitle;

  /// No description provided for @hisaabHint.
  ///
  /// In en, this message translates to:
  /// **'At month end, pick a vendor and type the amount they ask.'**
  String get hisaabHint;

  /// No description provided for @monthsSettled.
  ///
  /// In en, this message translates to:
  /// **'Months settled in a row: {n}'**
  String monthsSettled(String n);

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// No description provided for @hisaabCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill check'**
  String get hisaabCheckTitle;

  /// No description provided for @vendorAsks.
  ///
  /// In en, this message translates to:
  /// **'Vendor asks ₹'**
  String get vendorAsks;

  /// No description provided for @difference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get difference;

  /// No description provided for @matches.
  ///
  /// In en, this message translates to:
  /// **'Matches the register ✓'**
  String get matches;

  /// No description provided for @vendorAsksMore.
  ///
  /// In en, this message translates to:
  /// **'The vendor asks more than the register.'**
  String get vendorAsksMore;

  /// No description provided for @vendorAsksLess.
  ///
  /// In en, this message translates to:
  /// **'The vendor asks less than the register.'**
  String get vendorAsksLess;

  /// No description provided for @hintAllUsual.
  ///
  /// In en, this message translates to:
  /// **'Vendor counted every day as usual.'**
  String get hintAllUsual;

  /// No description provided for @hintSingleRate.
  ///
  /// In en, this message translates to:
  /// **'Vendor used {rate} for the whole month.'**
  String hintSingleRate(String rate);

  /// No description provided for @daysThatExplain.
  ///
  /// In en, this message translates to:
  /// **'Days that explain it'**
  String get daysThatExplain;

  /// No description provided for @noChangedDays.
  ///
  /// In en, this message translates to:
  /// **'Every day was as usual.'**
  String get noChangedDays;

  /// No description provided for @lineChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed to {qty}'**
  String lineChanged(String qty);

  /// No description provided for @lineRate.
  ///
  /// In en, this message translates to:
  /// **'Rate {oldRate} → {newRate}'**
  String lineRate(String oldRate, String newRate);

  /// No description provided for @freeLeave.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get freeLeave;

  /// No description provided for @settle.
  ///
  /// In en, this message translates to:
  /// **'Settle'**
  String get settle;

  /// No description provided for @cardTitle.
  ///
  /// In en, this message translates to:
  /// **'Hisaab card'**
  String get cardTitle;

  /// No description provided for @paidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid ✓ label'**
  String get paidLabel;

  /// No description provided for @paidLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Only a note for you on the card.'**
  String get paidLabelHint;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share. Please try again.'**
  String get shareFailed;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @hindiNumerals.
  ///
  /// In en, this message translates to:
  /// **'Hindi numerals'**
  String get hindiNumerals;

  /// No description provided for @hindiNumeralsHint.
  ///
  /// In en, this message translates to:
  /// **'Show १२३ instead of 123'**
  String get hindiNumeralsHint;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminder;

  /// No description provided for @reminderHint.
  ///
  /// In en, this message translates to:
  /// **'Off unless you turn it on'**
  String get reminderHint;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderExplainTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminderExplainTitle;

  /// No description provided for @reminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not allowed, so no reminder.'**
  String get reminderDenied;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @householdName.
  ///
  /// In en, this message translates to:
  /// **'Household name'**
  String get householdName;

  /// No description provided for @householdHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional. Shown only on the Hisaab card.'**
  String get householdHelper;

  /// No description provided for @yearPdf.
  ///
  /// In en, this message translates to:
  /// **'Make the year PDF'**
  String get yearPdf;

  /// No description provided for @yearPdfWithAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad to make the year PDF'**
  String get yearPdfWithAd;

  /// No description provided for @yearPdfHint.
  ///
  /// In en, this message translates to:
  /// **'One page per vendor for {year}'**
  String yearPdfHint(String year);

  /// No description provided for @adFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The ad did not load'**
  String get adFailedTitle;

  /// No description provided for @adFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Try again, or make the PDF now.'**
  String get adFailedBody;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @makeWithoutAd.
  ///
  /// In en, this message translates to:
  /// **'Make PDF now'**
  String get makeWithoutAd;

  /// No description provided for @deleteMonth.
  ///
  /// In en, this message translates to:
  /// **'Delete a month'**
  String get deleteMonth;

  /// No description provided for @deleteMonthBody.
  ///
  /// In en, this message translates to:
  /// **'All marks and settlements of this month are deleted for every vendor.'**
  String get deleteMonthBody;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteAll;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'All vendors, marks, rates and settled months are deleted from this phone.'**
  String get deleteAllBody;

  /// No description provided for @privacyLine.
  ///
  /// In en, this message translates to:
  /// **'No account, no login. We never receive your register.'**
  String get privacyLine;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get credits;

  /// No description provided for @creditsBody.
  ///
  /// In en, this message translates to:
  /// **'Hindi font: Noto Sans Devanagari by the Noto Project Authors, SIL Open Font License 1.1. Icons: Material Icons by Google (CC BY 4.0) and original studio drawings. Full licence texts are under Open-source licences.'**
  String get creditsBody;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get watchAd;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @offerTitle.
  ///
  /// In en, this message translates to:
  /// **'Year PDF'**
  String get offerTitle;

  /// No description provided for @offerBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to make your {year} PDF. One page per vendor.'**
  String offerBody(String year);

  /// No description provided for @loadingAd.
  ///
  /// In en, this message translates to:
  /// **'Loading ad…'**
  String get loadingAd;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
