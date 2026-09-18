import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'editor_provider.g.dart';

@riverpod
class EditorState extends _$EditorState {
  @override
  String? build() {
    return null;
  }

  void selectElement(String? id) {
    state = id;
  }
}
