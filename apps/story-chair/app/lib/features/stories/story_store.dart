import 'dart:convert';
import 'dart:io';

/// One answered question: an AAC recording in app-private storage.
class Story {
  const Story({
    required this.id,
    required this.questionId,
    required this.question,
    required this.otherQuestion,
    required this.createdAt,
    required this.fileName,
  });

  final String id;
  final String questionId;

  /// Question text in the language it was answered in.
  final String question;

  /// The same question in the other language (empty for own questions).
  final String otherQuestion;
  final DateTime createdAt;

  /// File name inside [StoryStore.recordingsDir].
  final String fileName;

  Map<String, Object> toJson() => {
    'id': id,
    'questionId': questionId,
    'question': question,
    'otherQuestion': otherQuestion,
    'createdAt': createdAt.toIso8601String(),
    'fileName': fileName,
  };

  static Story fromJson(Map<String, dynamic> j) => Story(
    id: j['id'] as String,
    questionId: j['questionId'] as String,
    question: j['question'] as String,
    otherQuestion: j['otherQuestion'] as String? ?? '',
    createdAt: DateTime.parse(j['createdAt'] as String),
    fileName: j['fileName'] as String,
  );
}

/// Stories on disk [SC-5]. Everything lives under the app-private support
/// directory (Android `filesDir`):
/// - `recordings/`: the .m4a files and `stories.json` (the index);
/// - `cards/`: picture cards made for sending.
/// Both folders are excluded from cloud backup in
/// `android/app/src/main/res/xml/` [SC-7].
///
/// File access is synchronous: the index is tiny and this keeps widget tests
/// simple.
class StoryStore {
  StoryStore(this.root);

  final Directory root;

  Directory get recordingsDir => Directory('${root.path}/recordings');
  Directory get cardsDir => Directory('${root.path}/cards');
  File get _index => File('${recordingsDir.path}/stories.json');

  List<Story>? _cache;

  /// Newest first. Entries whose audio file is missing are dropped.
  List<Story> all() {
    final cached = _cache;
    if (cached != null) return List.unmodifiable(cached);
    var list = <Story>[];
    try {
      if (_index.existsSync()) {
        final raw = jsonDecode(_index.readAsStringSync()) as List<dynamic>;
        list = [
          for (final e in raw.cast<Map<String, dynamic>>()) Story.fromJson(e),
        ];
      }
    } on FormatException {
      list = [];
    }
    list = list.where((s) => fileOf(s).existsSync()).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _cache = list;
    return List.unmodifiable(list);
  }

  File fileOf(Story s) => File('${recordingsDir.path}/${s.fileName}');

  /// A fresh path for a new recording.
  String newRecordingPath(DateTime now) {
    recordingsDir.createSync(recursive: true);
    return '${recordingsDir.path}/answer_${now.millisecondsSinceEpoch}.m4a';
  }

  Story add({
    required String path,
    required String questionId,
    required String question,
    required String otherQuestion,
    required DateTime createdAt,
  }) {
    final story = Story(
      id: 's${createdAt.microsecondsSinceEpoch}',
      questionId: questionId,
      question: question,
      otherQuestion: otherQuestion,
      createdAt: createdAt,
      fileName: path.split('/').last,
    );
    final list = [story, ...all()];
    _write(list);
    return story;
  }

  /// Removes the story's file from disk [SC-8].
  void delete(Story story) {
    final f = fileOf(story);
    if (f.existsSync()) f.deleteSync();
    _write(all().where((s) => s.id != story.id).toList());
  }

  /// "Delete all my recordings" [SC-8]: every recording, card and the index.
  void deleteAll() {
    for (final dir in [recordingsDir, cardsDir]) {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    }
    _cache = [];
  }

  void _write(List<Story> list) {
    recordingsDir.createSync(recursive: true);
    _index.writeAsStringSync(
      jsonEncode([for (final s in list) s.toJson()]),
      flush: true,
    );
    _cache = list;
  }
}
