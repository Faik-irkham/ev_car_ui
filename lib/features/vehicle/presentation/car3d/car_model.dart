import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

import 'car_arrival.dart';
import 'car_hood_swing.dart';
import 'car_part.dart';
import 'car_pose.dart';

/// Memberi model mobil 3D, atau null kalau perangkat tidak bisa merendernya.
typedef CarModelLoader = Future<CarModel?> Function();

/// Mobil beserta pantulannya di aspal, sorot lampunya, dan bagian-bagian yang
/// bisa bergerak.
class CarModel {
  CarModel._(Node template)
    : _car = _CarBody(template.clone()),
      _mirrored = _CarBody(template.clone()) {
    _mirrored.hideWhatTheRoadCannotShow();
    root
      ..add(_car.root)
      ..add(
        Node(name: 'Pantulan')
          ..scale = Vector3(1, -1, 1)
          ..add(_mirrored.root),
      );
    for (final side in [-1.0, 1.0]) {
      final light = SpotLight(
        color: Vector3(0.86, 0.93, 1),
        intensity: 0,
        range: 16,
        direction: Vector3(side * 0.06, -0.2, 1),
        innerConeAngle: 0,
        outerConeAngle: 0.95,
        // Meredup pelan, supaya aspal di dekat hidung mobil tidak menyilaukan.
        falloffExponent: 1,
      );
      _beams.add(light);
      root.add(
        Node(name: 'Sorot')
          ..position = Vector3(side * 0.62, 0.62, 2.3)
          ..addComponent(SpotLightComponent(light)),
      );
    }
  }

  static const _asset = 'assets/models/car.glb';

  /// Pantulan lampu saat mati, supaya reflektornya tidak tampak bolong.
  static const _lightsOffGlow = 0.25;
  static const _lightsOnGlow = 6.0;
  static const _beamIntensity = 60.0;

  static Future<Node>? _template;

  /// Berkas dan teksturnya dimuat sekali, lalu tiap panggung memakai salinan.
  static Future<CarModel?> load() async {
    try {
      final template = await (_template ??= _loadTemplate());
      return CarModel._(template);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'mobil 3D',
          context: ErrorDescription('saat memuat $_asset'),
        ),
      );
      return null;
    }
  }

  static Future<Node> _loadTemplate() async {
    await Scene.initializeStaticResources();
    return loadScene(_asset);
  }

  final root = Node(name: 'Mobil');
  final _CarBody _car;
  final _CarBody _mirrored;
  final _beams = <SpotLight>[];

  void apply(CarPose pose, CarArrival arrival) {
    root.position = Vector3(0, 0, arrival.offset);
    for (final body in [_car, _mirrored]) {
      body
        ..openHood(pose.hood)
        ..turnWheels(arrival.wheelTurn, arrival.steering);
    }
    // Lampu menyala selama melaju, lalu mengikuti status mobil setelah parkir.
    final headlight = math.max(
      pose.isSignalOn ? 1.0 : pose.lights,
      1 - arrival.steering,
    );
    _car.setGlow(
      headlight: _lightsOffGlow + headlight * (_lightsOnGlow - _lightsOffGlow),
      signal: pose.isSignalOn ? 6 : 0,
    );
    for (final beam in _beams) {
      beam.intensity = headlight * _beamIntensity;
    }
  }

  /// Bagian yang diketuk, dilihat dari node yang terkena sinar.
  static CarPart? partOf(Node node) {
    for (Node? current = node; current != null; current = current.parent) {
      final name = current.name;
      if (name.startsWith('Wheel')) return CarPart.tires;
      if (name.startsWith('BodyDoor')) {
        return name.endsWith('Window') ? CarPart.cabin : CarPart.doors;
      }
      if (name == 'BodyHeadlights') return CarPart.lights;
      if (name.startsWith('BodyHood') ||
          name == 'BodyNose' ||
          name == 'InteriorFrontTrunk') {
        return CarPart.hood;
      }
      if (name.startsWith('BodyRear') || name.startsWith('BodyTail')) {
        return CarPart.power;
      }
      if (name.startsWith('Interior') ||
          name.startsWith('BodyWind') ||
          name == 'BodyRoofPanel') {
        return CarPart.cabin;
      }
    }
    return null;
  }
}

/// Satu salinan badan mobil dan sendi-sendinya.
class _CarBody {
  _CarBody(this.root)
    : _hood = root.getChildByName('BodyHood')!,
      _headlight = _materialOf(root, 'BodyHeadlights'),
      _signal = _materialOf(root, 'BodyTurnsignalsRear') {
    _hoodClosed = _hood.position;
    for (final name in [
      'WheelFrontL',
      'WheelFrontR',
      'WheelRearL',
      'WheelRearR',
    ]) {
      final wheel = root.getChildByName(name)!;
      if (name.startsWith('WheelFront')) {
        _steered.add((wheel, wheel.localTransform.clone()));
      }
      for (final part in wheel.children) {
        // Kaliper rem tidak ikut berputar.
        if (part.name.endsWith('BrakePad')) continue;
        _spinning.add((part, part.localTransform.clone()));
      }
    }
  }

  /// Roda depan pada berkas modelnya terbelok sebanyak ini.
  static const _steeredRadians = math.pi / 6;

  final Node root;
  final Node _hood;
  late final Vector3 _hoodClosed;
  final PhysicallyBasedMaterial _headlight;
  final PhysicallyBasedMaterial _signal;
  final _steered = <(Node, Matrix4)>[];
  final _spinning = <(Node, Matrix4)>[];

  void openHood(double openness) {
    final swing = CarHoodSwing(openness);
    _hood
      ..rotation = Quaternion.axisAngle(Vector3(1, 0, 0), swing.angle)
      ..position = _hoodClosed + swing.offset;
  }

  void turnWheels(double turn, double steering) {
    for (final (part, rest) in _spinning) {
      part.localTransform = rest * Matrix4.rotationX(turn) as Matrix4;
    }
    final straighten = Matrix4.rotationZ(_steeredRadians * (1 - steering));
    for (final (wheel, rest) in _steered) {
      final center = rest.getTranslation();
      wheel.localTransform = (straighten * rest as Matrix4)
        ..setTranslation(center);
    }
  }

  void setGlow({required double headlight, required double signal}) {
    _headlight.emissiveStrength = headlight;
    _signal.emissiveStrength = signal;
  }

  /// Pantulannya samar dan terlihat dari bawah, jadi interior dan mesinnya
  /// tidak perlu digambar dua kali.
  void hideWhatTheRoadCannotShow() {
    void visit(Node node) {
      node
        ..renderOrder = -2
        ..shadowCastingMode = ShadowCastingMode.off
        ..raycastable = false;
      if (node.name.startsWith('Interior')) {
        node.visible = false;
      }
      node.children.forEach(visit);
    }

    visit(root);
  }

  static PhysicallyBasedMaterial _materialOf(Node root, String name) =>
      root.getChildByName(name)!.mesh!.primitives.first.material
          as PhysicallyBasedMaterial;
}
