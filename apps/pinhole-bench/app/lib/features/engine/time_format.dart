/// Time display. Pure Dart.
library;

/// Longest exposure the app will time: 30 days. Solargraphy (months) is
/// logged on cards, not timed. Also keeps every countdown far inside
/// Duration's range (QA D2).
const double maxExposureSeconds = 30 * 24 * 3600;

/// True when [seconds] can be shown and run as a countdown.
bool isTimeable(double seconds) =>
    seconds.isFinite && seconds > 0 && seconds <= maxExposureSeconds;

/// Exposure times: ≥ 60 s as m:ss (rounded to the second), under 60 s with
/// one decimal ("4.0 s"). Never throws: values that cannot be timed show
/// as "–" (callers show their own "too long" text first).
String formatExposure(double seconds) {
  if (!seconds.isFinite || seconds > maxExposureSeconds) return '–';
  if (seconds >= 59.95) return formatClock(seconds.round());
  return '${seconds.toStringAsFixed(1)} s';
}

/// m:ss for whole seconds (minutes are not capped: 75:12).
String formatClock(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final m = s ~/ 60;
  final r = s % 60;
  return '$m:${r.toString().padLeft(2, '0')}';
}

/// Countdown digits: remainder rounded up, so 0:00 shows only at the end.
/// Under 60 s with one decimal.
String formatRemaining(Duration d) {
  final ms = d.inMilliseconds;
  if (ms <= 0) return '0.0';
  final tenths = (ms / 100).ceil();
  // 59.9 s < remaining < 60 s would round up to "60.0": show 1:00 instead.
  if (tenths >= 600) return formatClock((ms / 1000).ceil());
  return (tenths / 10).toStringAsFixed(1);
}

/// Formats a meter time as typed: "1/25" for short times, "2" for long.
String formatMeterTime(double seconds) {
  if (seconds < 0.3) {
    final d = 1 / seconds;
    final r = d.roundToDouble();
    if ((d - r).abs() < 1e-6) return '1/${r.toInt()}';
    return '1/${d.toStringAsFixed(1)}';
  }
  final r = seconds.roundToDouble();
  if ((seconds - r).abs() < 1e-9) return r.toInt().toString();
  return seconds.toString();
}

/// Numbers in inputs and outputs: up to [digits] decimals, trailing zeros
/// dropped ("0.05", "50").
String formatNumber(double v, [int digits = 2]) {
  var s = v.toStringAsFixed(digits);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  return s;
}

/// Parses a typed decimal ("0,25" or "0.25").
double? parseNumber(String text) {
  final v = double.tryParse(text.trim().replaceAll(',', '.'));
  if (v == null || v.isNaN || v.isInfinite) return null;
  return v;
}
