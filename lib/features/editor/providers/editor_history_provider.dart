import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/models/editor/design_document.dart';

part 'editor_history_provider.g.dart';

class EditorHistoryState {
  final List<DesignDocument> past;
  final DesignDocument present;
  final List<DesignDocument> future;

  EditorHistoryState({
    required this.past,
    required this.present,
    required this.future,
  });

  bool get canUndo => past.isNotEmpty;
  bool get canRedo => future.isNotEmpty;

  EditorHistoryState copyWith({
    List<DesignDocument>? past,
    DesignDocument? present,
    List<DesignDocument>? future,
  }) {
    return EditorHistoryState(
      past: past ?? this.past,
      present: present ?? this.present,
      future: future ?? this.future,
    );
  }
}

@riverpod
class EditorHistory extends _$EditorHistory {
  static const int _maxHistory = 50;

  @override
  EditorHistoryState build() {
    // Initial state will be set by initialize()
    return EditorHistoryState(
      past: [],
      present: const DesignDocument(),
      future: [],
    );
  }

  void initialize(DesignDocument initial) {
    state = EditorHistoryState(
      past: [],
      present: initial,
      future: [],
    );
  }

  void record(DesignDocument next) {
    if (next == state.present) return;

    final newPast = List<DesignDocument>.from(state.past)..add(state.present);
    if (newPast.length > _maxHistory) {
      newPast.removeAt(0);
    }

    state = state.copyWith(
      past: newPast,
      present: next,
      future: [],
    );
  }

  void updatePresent(DesignDocument next) {
    state = state.copyWith(present: next);
  }

  void undo() {
    if (!state.canUndo) return;

    final newPast = List<DesignDocument>.from(state.past);
    final previous = newPast.removeLast();
    final newFuture = List<DesignDocument>.from(state.future)..add(state.present);

    state = state.copyWith(
      past: newPast,
      present: previous,
      future: newFuture,
    );
  }

  void redo() {
    if (!state.canRedo) return;

    final newFuture = List<DesignDocument>.from(state.future);
    final next = newFuture.removeLast();
    final newPast = List<DesignDocument>.from(state.past)..add(state.present);

    state = state.copyWith(
      past: newPast,
      present: next,
      future: newFuture,
    );
  }
}
