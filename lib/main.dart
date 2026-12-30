import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/di/app_dependencies.dart';

void main() {
  runApp(KelanaApp(dependencies: AppDependencies.mock()));
}
