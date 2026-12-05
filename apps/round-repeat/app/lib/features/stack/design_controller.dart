import 'package:flutter/foundation.dart';

import '../../engine/design.dart';
import '../../engine/limits.dart';
import '../storage/app_store.dart';

/// Holds the design being edited, with an undo stack (50 steps), and saves
/// every change to the store.
class DesignController extends ChangeNotifier {
  DesignController(this.store, this._design);

  final AppStore store;
  Design _design;
  final List<Design> _undo = [];

  Design get design => _design;
  bool get canUndo => _undo.isNotEmpty;
  int get undoDepth => _undo.length;

  /// Applies [next]. With [record] the previous state goes on the undo stack.
  void apply(Design next, {bool record = true}) {
    if (record) _push(_design);
    _design = next;
    notifyListeners();
    store.update(next);
  }

  /// Records the current state once, before a batch of unrecorded changes
  /// (a visit to the band editor). Returns a token for [endBatch].
  Design beginBatch() {
    _push(_design);
    return _design;
  }

  /// Drops the batch's undo entry if nothing changed.
  void endBatch(Design before) {
    if (identical(_design, before) && _undo.isNotEmpty) {
      _undo.removeLast();
      notifyListeners();
    }
  }

  void undo() {
    if (_undo.isEmpty) return;
    _design = _undo.removeLast();
    notifyListeners();
    store.update(_design);
  }

  void _push(Design d) {
    _undo.add(d);
    if (_undo.length > maxUndo) _undo.removeAt(0);
  }
}
