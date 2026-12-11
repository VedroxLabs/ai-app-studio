import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:studio_base/studio_base.dart';

import 'app/app_config.dart';
import 'app/studio_app.dart';
import 'features/data/folio_controller.dart';
import 'features/data/folio_store.dart';
import 'features/edition/edition_code.dart';

/// Registers the bundled OFL font licences on the licences page.
void registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in [
      ('Cormorant Garamond', 'assets/fonts/OFL-CormorantGaramond.txt'),
      ('Inter', 'assets/fonts/OFL-Inter.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString(file));
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Credits bundled assets (Material Icons font, CC BY 4.0) on the licence page.
  registerStudioLicenses();
  registerFontLicences();
  final services = StudioBaseServices.production(
    privacyPolicyUrl: AppConfig.privacyPolicyUrl,
  );
  final store = await FolioStore.open(
    databaseFactory,
    p.join(await getDatabasesPath(), FolioStore.fileName),
  );
  final key = AppConfig.editionKey();
  final controller = FolioController(
    store: store,
    verifier: key == null ? null : EditionVerifier(key),
  );
  await controller.load();
  // Ads-free and network-free: no consent form, no ads SDK. Bootstrap is
  // local only.
  runApp(StudioApp(services: services, controller: controller));
  await StudioBaseBootstrap(services).run();
}
