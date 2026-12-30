import 'package:equatable/equatable.dart';

/// Sisa ketebalan kampas rem dalam persen.
class BrakePads extends Equatable {
  const BrakePads({required this.frontPercent, required this.rearPercent});

  final int frontPercent;
  final int rearPercent;

  @override
  List<Object?> get props => [frontPercent, rearPercent];
}
