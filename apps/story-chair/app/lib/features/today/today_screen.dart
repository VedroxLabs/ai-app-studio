import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../common/widgets.dart';
import '../core/app_scope.dart';
import '../questions/question.dart';
import '../recording/speak_flow.dart';
import '../settings/settings_screen.dart';
import '../shelf/my_stories_screen.dart';

/// Screen 3, the home [U6]: today's question, Listen, the giant Speak button,
/// Another question, My Stories. No ads, ever.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  @override
  void initState() {
    super.initState();
    AppScope.servicesOf(context).analytics.logScreen('today');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctrl = AppScope.read(context);
      final q = ctrl.todayQuestion(AppScope.depsOf(context).clock());
      if (ctrl.autoRead && q != null) _listen(q);
    });
  }

  void _listen(Question q) {
    final lang = AppScope.read(context).lang;
    AppScope.depsOf(context).speaker.speak(q.text(lang), lang);
  }

  Future<void> _push(Widget screen) async {
    await AppScope.depsOf(context).speaker.stop();
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  Future<void> _speak(Question q) async {
    await AppScope.depsOf(context).speaker.stop();
    if (!mounted) return;
    await startSpeaking(context, q);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final ctrl = AppScope.of(context);
    final now = AppScope.depsOf(context).clock();
    final q = ctrl.todayQuestion(now);
    return Scaffold(
      appBar: AppBar(title: Text(s.appTitle)),
      body: PageBody(
        children: [
          Text(
            s.todayHeading,
            style: AppTheme.text(22, bold: true, color: null),
          ),
          const SizedBox(height: 8),
          if (q == null)
            Text(s.noQuestions, style: Theme.of(context).textTheme.titleLarge)
          else
            Text(
              q.text(ctrl.lang),
              key: const Key('today-question'),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          if (q != null && ctrl.answeredToday(now)) ...[
            gap16,
            Text(s.answeredToday, style: Theme.of(context).textTheme.bodySmall),
          ],
          gap24,
          BigButton(
            label: s.listen,
            glyph: Glyph.listen,
            onPressed: q == null ? null : () => _listen(q),
          ),
          gap24,
          Center(
            child: RoundActionButton(
              key: const Key('speak'),
              label: s.speak,
              glyph: Glyph.speak,
              onPressed: q == null ? null : () => _speak(q),
            ),
          ),
          gap24,
          BigButton(
            label: s.anotherQuestion,
            glyph: Glyph.another,
            onPressed: () {
              AppScope.depsOf(context).speaker.stop();
              final next = ctrl.skipQuestion();
              if (ctrl.autoRead && next != null) _listen(next);
            },
          ),
          gap16,
          BigButton(
            label: s.myStories,
            glyph: Glyph.shelf,
            onPressed: () => _push(const MyStoriesScreen()),
          ),
          gap16,
          BigButton(
            label: s.settings,
            onPressed: () => _push(const SettingsScreen()),
          ),
        ],
      ),
    );
  }
}
