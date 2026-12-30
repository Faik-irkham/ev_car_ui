import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

List<String> _importsIn(String layer) => [
  for (final file in Directory('lib/features').listSync(recursive: true))
    if (file is File &&
        file.path.endsWith('.dart') &&
        file.path.contains('/$layer/'))
      for (final line in file.readAsLinesSync())
        if (line.startsWith('import ')) '${file.path}: $line',
];

void main() {
  test('domain tidak bergantung pada Flutter, data, atau presentation', () {
    final imports = _importsIn('domain');
    expect(imports, isNotEmpty);
    expect(
      imports.where(
        (line) => RegExp(
          r'package:(flutter|material_ui|go_router)|/data/|/presentation/',
        ).hasMatch(line.split(': ').last),
      ),
      isEmpty,
    );
  });

  test('presentation tidak mengakses lapisan data', () {
    final imports = _importsIn('presentation');
    expect(imports, isNotEmpty);
    expect(
      imports.where((line) => line.split(': ').last.contains('/data/')),
      isEmpty,
    );
  });
}
