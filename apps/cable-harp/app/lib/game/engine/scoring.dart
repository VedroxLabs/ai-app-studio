/// Reward economy (spec "Reward economy").
///
/// Score = catches x 10 + clean x 15 + best combo x 20.
int spanScore({
  required int catches,
  required int clean,
  required int bestCombo,
}) => catches * 10 + clean * 15 + bestCombo * 20;

/// Share of rated catches (those made while the beat runs) that were clean.
double cleanRatio({required int clean, required int rated}) =>
    rated == 0 ? 0 : clean / rated;

/// One star for reaching the tower; two for <= 1 fall and >= 50 % clean;
/// three for no falls and >= 75 % clean.
int starsFor({
  required bool reached,
  required int falls,
  required int clean,
  required int rated,
}) {
  if (!reached) return 0;
  final ratio = cleanRatio(clean: clean, rated: rated);
  if (falls == 0 && ratio >= 0.75) return 3;
  if (falls <= 1 && ratio >= 0.5) return 2;
  return 1;
}

/// Long Span: distance in metres plus the run score.
int longSpanScore({required int metres, required int score}) => metres + score;
