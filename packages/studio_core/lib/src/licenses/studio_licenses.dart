import 'package:flutter/foundation.dart';

import 'material_icons_license_text.dart';

export 'material_icons_license_text.dart' show materialIconsLicenseText;

/// Package name under which the Material Icons font licence is listed on the
/// "Open-source licences" page.
const String materialIconsLicensePackage = 'Material Icons';

/// Credit line shown above the licence text.
const String materialIconsCredit =
    'Material Icons font (MaterialIcons-Regular.otf) by Google, bundled from '
    'the Flutter SDK. Licensed under the Creative Commons Attribution 4.0 '
    'International licence (CC BY 4.0): '
    'https://creativecommons.org/licenses/by/4.0/';

bool _registered = false;

/// Adds licences for assets every studio app bundles but that Flutter does not
/// list in NOTICES by itself. Today that is the Material Icons font
/// (`uses-material-design: true`), which the SDK ships under CC BY 4.0.
///
/// Call it in `main()` before `runApp`. It is idempotent, and
/// [StudioBootstrap.run] also calls it, so apps that only run bootstrap are
/// covered too.
void registerStudioLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(<String>[
      materialIconsLicensePackage,
    ], '$materialIconsCredit\n\n$materialIconsLicenseText');
  });
}
