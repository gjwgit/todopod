/// Host widgets from packages still built on package:flutter/material.
///
// Time-stamp: <Tuesday 2026-12-08 09:00:00 +1100 Graham Williams>
///
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3

library;

// 20261208 gjw The legacy library is imported only to supply the legacy
// Material that its own InkWell looks for. Remove with this helper.

// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;

import 'package:material_ui/material_ui.dart';

/// Wrap [child] so widgets from packages not yet migrated to material_ui
/// (flutter_markdown_plus's MarkdownBody, table_calendar's header, printing's
/// PdfPreview) find the app's theme, the legacy MaterialLocalizations, and a
/// legacy Material.
///
/// Without the bridge they style themselves from package:flutter/material's
/// own Theme, find none, and fall back to the default light theme, leaving
/// dark text on a dark background. Without the legacy Material, their
/// InkWells assert "No Material widget found", since material_ui's Scaffold
/// supplies only its own Material.

Widget legacyMaterial(Widget child) {
  // 20261208 gjw The bridge is deprecated as a temporary migration aid.
  // Remove this helper once flutter_markdown_plus, table_calendar and
  // printing import material_ui.

  // ignore: deprecated_member_use
  return MaterialUiCompatibilityBridge(
    child: legacy.Material(
      type: legacy.MaterialType.transparency,
      child: child,
    ),
  );
}
