/// LocalStore — the task lists held on this device until a Pod is in use.
///
// Time-stamp: <Sunday 2026-12-20 09:00:00 +1100 Graham Williams>
///
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3 (the "License");
///
/// License: https://opensource.org/license/gpl-3-0

library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:todopod/models/task.dart';

/// Active and completed tasks kept in SharedPreferences on this device.
///
/// TodoPod opens straight into the app with no login, and the tasks made
/// then live here. At the first Pod login they are merged into the Pod and
/// this copy is cleared, after which the Pod is the home for the tasks.
///
/// PRIVACY. The Pod copy is encrypted; this one is plain JSON in the app's
/// private storage, readable by anything with access to the unlocked device.
/// It never leaves the device.

class LocalStore {
  LocalStore._();

  static const _todoKey = 'local_todo';
  static const _doneKey = 'local_done';

  /// Write both lists. Failures are logged, never thrown.

  static Future<void> save(List<Task> todo, List<Task> done) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_todoKey, _encode(todo));
      await prefs.setString(_doneKey, _encode(done));
    } catch (e) {
      debugPrint('[LocalStore] save error: $e');
    }
  }

  /// Read both lists, empty when there are none.

  static Future<(List<Task>, List<Task>)> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      return (
        _decode(prefs.getString(_todoKey)),
        _decode(prefs.getString(_doneKey)),
      );
    } catch (e) {
      debugPrint('[LocalStore] load error: $e');

      return (<Task>[], <Task>[]);
    }
  }

  /// Forget the device copy, once it has been merged into the Pod.

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_todoKey);
    await prefs.remove(_doneKey);
  }

  static String _encode(List<Task> tasks) =>
      jsonEncode(tasks.map((t) => t.toJson()).toList());

  /// Decode a stored JSON array, treating anything unparseable as empty
  /// rather than refusing to start.

  static List<Task> _decode(String? json) {
    if (json == null || json.isEmpty) return [];
    try {
      return (jsonDecode(json) as List)
          .map((j) => Task.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[LocalStore] discarding unreadable data: $e');

      return [];
    }
  }
}
