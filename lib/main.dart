import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/di/app_dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicense);
  runApp(KelanaApp(dependencies: await AppDependencies.createMock()));
}

Stream<LicenseEntry> _fontLicense() async* {
  yield LicenseEntryWithLineBreaks([
    'Plus Jakarta Sans',
  ], await rootBundle.loadString('assets/fonts/OFL.txt'));
}
