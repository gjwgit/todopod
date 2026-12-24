/// TodoPod — application scaffold configuration.
///
// Time-stamp: <Friday 2026-09-25 22:21:41 +1000 Graham Williams>
///
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0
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

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:solidpod/solidpod.dart';
import 'package:solidui/solidui.dart';

import 'package:todopod/constants/app.dart';
import 'package:todopod/screens/done_screen.dart';
import 'package:todopod/screens/import_screen.dart';
import 'package:todopod/screens/kanban_screen.dart';
import 'package:todopod/screens/overdue_screen.dart';
import 'package:todopod/screens/planner_screen.dart';
import 'package:todopod/screens/settings_screen.dart';
import 'package:todopod/screens/tasks_screen.dart';
import 'package:todopod/services/app_provider.dart'
    show AppProvider, StartupPhase;
import 'package:todopod/services/pod_login_record.dart';
import 'package:todopod/widgets/pod_refresh_action.dart';

const appScaffold = AppScaffold();

class AppScaffold extends StatefulWidget {
  const AppScaffold({super.key});

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initKeys());
  }

  // 20261220 gjw Runs again each time the app is pushed over the login page,
  // so a login (or logout) from within the app lands here too. Logged out,
  // or with the security key declined, the tasks live on this device; with a
  // key in hand they live on the Pod, and load() merges the device tasks in.

  Future<void> _initKeys() async {
    final provider = context.read<AppProvider>();
    // 20261224 gjw Not yet known whether there is a Pod to unlock, so the
    // overlay first says only that the data is loading. See below.

    provider.setStartupPhase(StartupPhase.loading);
    try {
      var onPod = false;
      try {
        onPod = await isUserLoggedIn();
      } on Object catch (e) {
        debugPrint('[AppScaffold] login state unknown, using device: $e');
      }

      // 20261223 gjw From now on, start-up shows the login page whenever the
      // saved session cannot be restored. Recorded before the security key
      // is asked for: a login whose key was declined is a login all the same.

      if (onPod) await PodLoginRecord.note();

      // 20261224 gjw Only with a Pod login is there a Pod to unlock. Without
      // one the data comes from this device, and the overlay keeps saying
      // that it is loading.

      if (onPod) provider.setStartupPhase(StartupPhase.unlocking);
      if (onPod) {
        if (!mounted) return;
        onPod = await getKeyFromUserIfRequired(context, widget);
      }
      if (!mounted) return;
      provider.setOnPod(onPod);
      provider.setStartupPhase(StartupPhase.loading);
      await provider.load();
    } on Exception catch (e) {
      debugPrint('[AppScaffold] key/load error: $e');
    } finally {
      provider.setStartupPhase(StartupPhase.ready);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Only rebuild this scaffold when isKeySaved itself changes — not on
    // every AppProvider notify (which happens on loads, edits, sorts,
    // filters, etc).
    return Selector<AppProvider, bool>(
      selector: (_, p) => p.isKeySaved,
      builder: (context, isKeySaved, _) => SolidScaffold(
        aboutConfig: SolidAboutConfig(
          applicationName: appTitle.split(' - ')[0],
          applicationIcon: Image.asset(
            'assets/images/app_icon.png',
            width: 64,
            height: 64,
          ),
          applicationLegalese: '''

          © 2026 Togaware Pty Ltd

          ''',
          text: '''

          TodoPod is a Trello-like personal task manager that stores your tasks
          encrypted in your personal Solid Pod, so your data stays under your
          control. Your Solid Pod can be hosted on any Solid server and being
          encrypted it is protected against casual access to your data by
          anyone, including the server administrators.

          ### Key features

          - Tasks list ordered by priority
          - Kanban boards to drag cards between priorities/contexts
          - Planner calendar by due date with tasks marked
          - Overdue list of tasks whose due date has passed
          - Done list with one-tap restore
          - Import/export of the open todo.txt format
          - Share task lists with other Pod owners
          - Security key management for encrypted data
          - Theme switching (light / dark / system)

          For more information, visit the
          [TodoPod](https://github.com/gjwgit/todopod) GitHub repository and our
          [Australian Solid Community](https://solidcommunity.au) web site.

          ''',
          docsUrl: 'https://gjwgit.github.io/todopod',
        ),
        themeToggle: const SolidThemeToggleConfig(enabled: true),
        appBar: SolidAppBarConfig(
          title: appTitle.split(' - ')[0],
          versionConfig: const SolidVersionConfig(
            changelogUrl:
                'https://github.com/gjwgit/todopod/blob/dev/CHANGELOG.md',
          ),
          actions: [
            buildPodRefreshAction(
              context: context,
              onRefresh: context.read<AppProvider>().refreshFromPod,
            ),
          ],
        ),
        menu: [
          const SolidMenuItem(
            title: 'Tasks',
            icon: Icons.home,
            tooltip: '**Tasks**\n\nYour todo list.',
            child: TasksScreen(),
          ),
          const SolidMenuItem(
            title: 'Kanban',
            icon: Icons.view_kanban_outlined,
            tooltip:
                '**Kanban**\n\n'
                'Board view of tasks by priority. '
                'Long-press and drag a card to change its priority.',
            child: KanbanScreen(),
          ),
          const SolidMenuItem(
            title: 'Planner',
            icon: Icons.calendar_month_outlined,
            tooltip:
                '**Planner**\n\n'
                'Calendar view of tasks by due date. '
                'Tap a day to see what is due.',
            child: PlannerScreen(),
          ),
          const SolidMenuItem(
            title: 'Overdue',
            icon: Icons.event_busy,
            tooltip:
                '**Overdue**\n\n'
                'Tasks whose due date has passed and that are not yet done, '
                'oldest first. Tap a task to reschedule or edit it, or tap the '
                'checkbox to mark it done.',
            child: OverdueScreen(),
          ),
          const SolidMenuItem(
            title: 'Done',
            icon: Icons.check_circle_outline,
            tooltip:
                '**Done**\n\nCompleted tasks. Tap the checkbox to restore.',
            child: DoneScreen(),
          ),
          const SolidMenuItem(
            title: 'Export/Import',
            icon: Icons.save_alt,
            tooltip:
                '**Export/Import**\n\n'
                'Export and import all tasks to/from JSON, or import and export '
                'Todo.txt files.',
            child: ImportScreen(),
          ),
          const SolidMenuItem(
            title: 'Settings',
            icon: Icons.settings,
            tooltip:
                '**Settings**\n\n'
                'Priority guide, sharing and preferences.',
            child: SettingsScreen(),
          ),
        ],
        statusBar: SolidStatusBarConfig(
          loginStatus: const SolidLoginStatus(),
          serverInfo: const SolidServerInfo(
            serverUri: SolidConfig.defaultServerUrl,
          ),
          securityKeyStatus: SolidSecurityKeyStatus(
            isKeySaved: isKeySaved,
            title: 'TodoPod Security Keys',
            tooltip:
                '**Security Keys**\n\n'
                'Manage your Solid Pod encryption key.\n'
                'Tap to view, change or forget the key.',
            onKeyStatusChanged: (hasKey) {
              final provider = context.read<AppProvider>();
              final wasKeySaved = provider.isKeySaved;
              provider.setKeySaved(hasKey);

              // 20261220 gjw A key entered later, after it was declined at
              // startup, moves the tasks from the device to the Pod. A key
              // can outlive a logout, so the login is checked as well.

              if (hasKey && !wasKeySaved) {
                isUserLoggedIn().then((loggedIn) {
                  if (loggedIn) provider.setOnPod(true);
                  provider.load();
                });
              }
            },
          ),
        ),
      ),
    );
  }
}
