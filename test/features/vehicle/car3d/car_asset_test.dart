import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Isi model yang diandalkan `CarModel`. Rendernya butuh GPU, jadi di sini
/// hanya berkasnya yang diperiksa.
void main() {
  final bytes = File('assets/models/car.glb').readAsBytesSync();
  final jsonLength = ByteData.sublistView(bytes).getUint32(12, Endian.little);
  final gltf = jsonDecode(
    utf8.decode(bytes.sublist(20, 20 + jsonLength)),
  ) as Map<String, dynamic>;
  final names = [for (final node in gltf['nodes'] as List) node['name']];

  test('bagian yang digerakkan kode ada di model', () {
    expect(
      names,
      containsAll(['BodyHood', 'BodyHeadlights', 'BodyTurnsignalsRear']),
    );
  });

  test('hanya panel kap yang terangkat, dan di bawahnya ada bagasi', () {
    final nodes = (gltf['nodes'] as List).cast<Map<String, dynamic>>();
    List<Object?> childrenOf(String name) => [
      for (final i
          in nodes.singleWhere((n) => n['name'] == name)['children'] as List)
        nodes[i as int]['name'],
    ];
    expect(childrenOf('BodyHood'), isNot(contains('BodyHeadlights')));
    expect(childrenOf('BodyNose'), contains('BodyHeadlights'));
    expect(names, contains('InteriorFrontTrunk'));
    expect(names, isNot(contains('Engine')));
  });

  test('logo pembuat model tidak ikut, dan atribusinya ada', () {
    expect(names, isNot(contains('InteriorSteeringEmblem')));
    expect((gltf['images'] as List).length, 9);
    expect(gltf['asset']['copyright'], contains('CC BY 4.0'));
    expect(
      File('assets/models/LICENSE.txt').readAsStringSync(),
      allOf(contains('Eric Chadwick'), contains('creativecommons.org')),
    );
  });
}
