import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

/// Jalan malam di bawah mobil: aspal yang menggelap ke tepi dan marka putus
/// di kedua sisinya.
class RoadSet {
  RoadSet() {
    node.addAll([_asphalt(), _marks()]);
  }

  static const _roadLength = 60.0;
  static const _markLength = 1.5;
  static const _markGap = 1.5;
  static const _markWidth = 0.13;
  static const _markSide = 2.15;
  static const _firstMark = -27.0;
  static const _lastMark = 9.0;

  final node = Node(name: 'Jalan');

  /// Setengah tembus pandang di tengah, supaya pantulan mobil terlihat samar
  /// seperti di aspal basah, dan menghilang di tepi.
  static Node _asphalt() {
    const size = 256;
    final pixels = Uint8List(size * size * 4);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final dx = (x + 0.5) / size * 2 - 1;
        final dy = (y + 0.5) / size * 2 - 1;
        final edge = (1 - math.sqrt(dx * dx + dy * dy)).clamp(0.0, 1.0);
        final fade = edge * edge * (3 - 2 * edge);
        final i = (y * size + x) * 4;
        pixels.fillRange(i, i + 3, 255);
        pixels[i + 3] = (fade * 0.9 * 255).round();
      }
    }
    final material = PhysicallyBasedMaterial()
      ..alphaMode = AlphaMode.blend
      ..baseColorFactor = Vector4(0.016, 0.02, 0.023, 1)
      ..baseColorTexture = Texture2D.fromPixels(
        pixels,
        size,
        size,
        sampling: const TextureSampling(mipmaps: false),
      )
      ..metallicFactor = 0
      ..roughnessFactor = 0.62;
    return Node(
        name: 'Aspal',
        mesh: Mesh(
          PlaneGeometry(width: _roadLength, depth: _roadLength),
          material,
        ),
      )
      ..renderOrder = -1
      ..shadowCastingMode = ShadowCastingMode.off
      ..raycastable = false;
  }

  static Node _marks() {
    final positions = <double>[];
    final colors = <double>[];
    final indices = <int>[];
    for (final side in [-_markSide, _markSide]) {
      for (var z = _firstMark; z < _lastMark; z += _markLength + _markGap) {
        final base = positions.length ~/ 3;
        for (final (x, end) in [
          (-_markWidth / 2, z),
          (_markWidth / 2, z),
          (_markWidth / 2, z + _markLength),
          (-_markWidth / 2, z + _markLength),
        ]) {
          positions.addAll([side + x, 0.004, end]);
          final fade = (1 - end.abs() / 27).clamp(0.0, 1.0);
          colors.addAll([1, 1, 1, fade * fade]);
        }
        indices.addAll([base, base + 2, base + 1, base, base + 3, base + 2]);
      }
    }
    final material = UnlitMaterial()
      ..alphaMode = AlphaMode.blend
      ..baseColorFactor = Vector4(0.62, 0.7, 0.68, 0.75);
    return Node(
        name: 'Marka',
        mesh: Mesh(
          MeshGeometry.fromArrays(
            positions: Float32List.fromList(positions),
            normals: Float32List.fromList([
              for (var i = 0; i < positions.length ~/ 3; i++) ...[0, 1, 0],
            ]),
            colors: Float32List.fromList(colors),
            indices: indices,
          ),
          material,
        ),
      )
      ..renderOrder = -0.5
      ..shadowCastingMode = ShadowCastingMode.off
      ..raycastable = false;
  }
}
