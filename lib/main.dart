import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/di/app_dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_assetLicenses);
  runApp(KelanaApp(dependencies: await AppDependencies.createMock()));
}

Stream<LicenseEntry> _assetLicenses() async* {
  yield LicenseEntryWithLineBreaks([
    'Plus Jakarta Sans',
  ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  yield LicenseEntryWithLineBreaks([
    'Model mobil 3D',
  ], await rootBundle.loadString('assets/models/LICENSE.txt'));
}
