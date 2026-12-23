/// TodoPod — the primary [MaterialApp] widget.
///
// Time-stamp: <Saturday 2026-10-10 21:39:15 +1100 Graham Williams>
///
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0.
//
// This program is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// This program is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
// FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
// details.
//
// You should have received a copy of the GNU General Public License along with
// this program. If not, see <https://opensource.org/license/gpl-3-0>.
///
/// Authors: Graham Williams

library;

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:material_ui/material_ui.dart';
import 'package:solidui/solidui.dart';

import 'package:todopod/app_scaffold.dart';
import 'package:todopod/constants/app.dart';

// 20260429 gjw This widget is the root of the application. On startup it will
// call upon [SolidLogin] to connect to the user's Pod stored within the user's
// data vault on their chosen Solid server.

class App extends StatelessWidget {
  const App({super.key, this.skipLogin = true});

  /// Whether to go straight into the app at start-up, rather than show the
  /// login page. A saved session that can be restored goes straight in
  /// either way. See PodLoginRecord.

  final bool skipLogin;

  @override
  Widget build(BuildContext context) {
    return SolidThemeApp(
      // 20260429 gjw We can manually turn off the debug banner. It is turned
      // off automatically for a `flutter --release`.
      //
      debugShowCheckedModeBanner: true,

      title: appTitle,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3A6B3A)),
        useMaterial3: true,

        // 20260729 gjw Understated SnackBars: floating, rounded, and quiet.
        // This is the neutral fallback for a SnackBar built directly;
        // showPositiveSnackBar overrides the background with a soft green bar.
        // 20260921 gjw The theme itself now comes from solidui, shared with
        // the rest of the app suite.
        snackBarTheme: solidSnackBarTheme,
      ),

      // 20261220 gjw Login is NOT required to start, as for radiopod and
      // photopod. Tasks are kept on this device until the user logs in to a
      // Pod, from the status bar; they are then merged into the Pod. After
      // that a saved session is restored at start-up (autoLogin), so the Pod
      // is used by default.
      //
      // 20261223 gjw Once a Pod has been used, a session that cannot be
      // restored stops at the login page instead, whose close button still
      // goes into the app with the tasks on this device.
      home: SolidLogin(
        skipLogin: skipLogin,
        appDirectory: appDirectory,
        title: appTitle.replaceAll(' - ', '\n'),
        image: const AssetImage('assets/images/app_image.jpg'),
        logo: const AssetImage('assets/images/app_icon.png'),
        link: 'https://github.com/gjwgit/todopod',
        clientId: 'https://gjwgit.github.io/todopod/client-profile.jsonld',
        redirectUris: kIsWeb
            ? ['${Uri.base.origin}/redirect.html']
            : const [
                'com.togaware.todopod://redirect',
                'http://localhost:4400/redirect.html',
              ],
        // 20260808 gjw Mounted here, inside the MaterialApp, so a Navigator
        // exists for the dialog and the listener outlives individual screens.
        // It reports Pod writes that nothing awaits — a drag-reorder or a
        // Restore tap — which would otherwise fail silently.
        child: const SolidWriteFailureListener(child: appScaffold),
      ),
    );
  }
}
