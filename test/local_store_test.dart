/// Tests for keeping tasks on the device until a Pod login.
///
/// The Pod side (and the merge into it at the first login) needs a live Pod
/// and is left to manual testing; these cover the device store and the
/// provider's use of it while logged out.
///
library;

// Run: flutter test test/local_store_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:todopod/models/task.dart';
import 'package:todopod/services/app_provider.dart';
import 'package:todopod/services/local_store.dart';

Task _task(String id, {bool completed = false}) => Task(
  id: id,
  description: 'Task $id',
  completed: completed,
  creationDate: DateTime(2026, 12, 21),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('LocalStore', () {
    test('loads empty lists when nothing is saved', () async {
      final (todo, done) = await LocalStore.load();

      expect(todo, isEmpty);
      expect(done, isEmpty);
    });

    test('round-trips both lists and clears them', () async {
      await LocalStore.save([_task('a')], [_task('b', completed: true)]);
      final (todo, done) = await LocalStore.load();

      expect(todo.single.id, 'a');
      expect(done.single.id, 'b');

      await LocalStore.clear();
      final (after, _) = await LocalStore.load();

      expect(after, isEmpty);
    });

    test('unreadable data loads as empty', () async {
      SharedPreferences.setMockInitialValues({'local_todo': 'not json'});
      final (todo, _) = await LocalStore.load();

      expect(todo, isEmpty);
    });
  });

  group('AppProvider logged out', () {
    test('starts on the device, not the Pod', () {
      expect(AppProvider().onPod, isFalse);
    });

    test('saves to the device and loads back', () async {
      final provider = AppProvider()..addTask(_task('a'));
      provider.completeTask('a');
      provider.addTask(_task('c'));

      expect(await provider.saveAllToPod(), isNull);

      final reloaded = AppProvider();
      await reloaded.load();

      expect(reloaded.tasks.single.id, 'c');
      expect(reloaded.doneTasks.single.id, 'a');
    });
  });

  // 20261224 gjw A Pod that has not been read is never written: the list in
  // memory may be empty, and saving it would replace the Pod's tasks.

  group('AppProvider on an unread Pod', () {
    test('refuses to save, leaving the Pod alone', () async {
      final provider = AppProvider()
        ..addTask(_task('a'))
        ..setOnPod(true);
      final err = await provider.saveAllToPod();
      expect(err, contains('not been read from your Pod'));
      expect(provider.error, err);
    });
  });
}
