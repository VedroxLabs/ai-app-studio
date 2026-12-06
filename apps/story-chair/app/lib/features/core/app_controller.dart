import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/strings.dart';
import '../questions/question.dart';

/// App state kept in local preferences: language, first-run flags, the
/// storyteller's first name, decks, family-typed questions, reminder and the
/// question queue. Nothing here leaves the phone.
class AppController extends ChangeNotifier {
  AppController._(this._prefs, this.bank, AppLang deviceLang)
    : lang = AppLang.fromCode(_prefs.getString(_kLang) ?? deviceLang.code) {
    languageChosen = _prefs.getBool(_kLangChosen) ?? false;
    setupDone = _prefs.getBool(_kSetupDone) ?? false;
    name = _prefs.getString(_kName) ?? '';
    final d = _prefs.getStringList(_kDecks);
    decks = d == null ? {...kDecks} : d.toSet();
    autoRead = _prefs.getBool(_kAutoRead) ?? false;
    includeCard = _prefs.getBool(_kCard) ?? true;
    micExplained = _prefs.getBool(_kMicExplained) ?? false;
    reminderOn = _prefs.getBool(_kReminderOn) ?? false;
    reminderHour = _prefs.getInt(_kReminderHour) ?? 10;
    reminderMinute = _prefs.getInt(_kReminderMinute) ?? 0;
    final c = _prefs.getString(_kCustom);
    custom = c == null
        ? []
        : [
            for (final e in (jsonDecode(c) as List<dynamic>))
              CustomQuestion.fromJson(e as Map<String, dynamic>),
          ];
    final q = _prefs.getString(_kQueue);
    queueState = q == null
        ? const QuestionState()
        : QuestionState.fromJson(jsonDecode(q) as Map<String, dynamic>);
  }

  static Future<AppController> load({
    required QuestionBank bank,
    required AppLang deviceLang,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    return AppController._(prefs, bank, deviceLang);
  }

  static const _kLang = 'bv.lang';
  static const _kLangChosen = 'bv.lang_chosen';
  static const _kSetupDone = 'bv.setup_done';
  static const _kName = 'bv.name';
  static const _kDecks = 'bv.decks';
  static const _kAutoRead = 'bv.auto_read';
  static const _kCard = 'bv.include_card';
  static const _kMicExplained = 'bv.mic_explained';
  static const _kReminderOn = 'bv.reminder_on';
  static const _kReminderHour = 'bv.reminder_hour';
  static const _kReminderMinute = 'bv.reminder_minute';
  static const _kCustom = 'bv.custom_questions';
  static const _kQueue = 'bv.queue';

  final SharedPreferences _prefs;
  final QuestionBank bank;

  AppLang lang;
  late bool languageChosen;
  late bool setupDone;
  late String name;
  late Set<String> decks;
  late bool autoRead;
  late bool includeCard;
  late bool micExplained;
  late bool reminderOn;
  late int reminderHour;
  late int reminderMinute;
  late List<CustomQuestion> custom;
  late QuestionState queueState;

  Strings get strings => Strings(lang);

  QuestionQueue get _queue =>
      QuestionQueue(bank: bank, custom: custom, decks: decks);

  Future<void> setLang(AppLang value) async {
    lang = value;
    languageChosen = true;
    await _prefs.setString(_kLang, value.code);
    await _prefs.setBool(_kLangChosen, true);
    notifyListeners();
  }

  Future<void> finishSetup() async {
    setupDone = true;
    await _prefs.setBool(_kSetupDone, true);
    notifyListeners();
  }

  Future<void> setName(String value) async {
    name = value.trim();
    await _prefs.setString(_kName, name);
    notifyListeners();
  }

  Future<void> setDeck(String deck, bool enabled) async {
    final next = {...decks};
    enabled ? next.add(deck) : next.remove(deck);
    decks = next;
    await _prefs.setStringList(_kDecks, [
      for (final d in kDecks)
        if (decks.contains(d)) d,
    ]);
    notifyListeners();
  }

  Future<void> setAutoRead(bool value) async {
    autoRead = value;
    await _prefs.setBool(_kAutoRead, value);
    notifyListeners();
  }

  Future<void> setIncludeCard(bool value) async {
    includeCard = value;
    await _prefs.setBool(_kCard, value);
    notifyListeners();
  }

  Future<void> setMicExplained() async {
    micExplained = true;
    await _prefs.setBool(_kMicExplained, true);
  }

  Future<void> setReminder({required bool on, int? hour, int? minute}) async {
    reminderOn = on;
    if (hour != null) reminderHour = hour;
    if (minute != null) reminderMinute = minute;
    await _prefs.setBool(_kReminderOn, on);
    await _prefs.setInt(_kReminderHour, reminderHour);
    await _prefs.setInt(_kReminderMinute, reminderMinute);
    notifyListeners();
  }

  Future<void> addCustom(String text, DateTime now) async {
    final t = text.trim();
    if (t.isEmpty) return;
    custom = [
      ...custom,
      CustomQuestion(id: 'c${now.microsecondsSinceEpoch}', text: t),
    ];
    await _saveCustom();
  }

  Future<void> editCustom(String id, String text) async {
    final t = text.trim();
    if (t.isEmpty) return;
    custom = [
      for (final c in custom) c.id == id ? CustomQuestion(id: id, text: t) : c,
    ];
    await _saveCustom();
  }

  Future<void> deleteCustom(String id) async {
    custom = custom.where((c) => c.id != id).toList();
    await _saveCustom();
  }

  Future<void> _saveCustom() async {
    await _prefs.setString(
      _kCustom,
      jsonEncode([for (final c in custom) c.toJson()]),
    );
    notifyListeners();
  }

  /// Today's question; persists the queue if it moved.
  Question? todayQuestion(DateTime now) {
    final (q, s) = _queue.today(queueState, now);
    _setQueue(s);
    return q;
  }

  /// "Another question".
  Question? skipQuestion() {
    final (q, s) = _queue.skip(queueState);
    _setQueue(s);
    notifyListeners();
    return q;
  }

  void markAnswered(DateTime now) {
    _setQueue(_queue.markAnswered(queueState, now));
  }

  bool answeredToday(DateTime now) => queueState.answeredOn == dayKey(now);

  void _setQueue(QuestionState s) {
    if (jsonEncode(s.toJson()) == jsonEncode(queueState.toJson())) return;
    queueState = s;
    _prefs.setString(_kQueue, jsonEncode(s.toJson()));
  }
}
