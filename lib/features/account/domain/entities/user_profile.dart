import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({required this.name, required this.email});

  final String name;
  final String email;

  /// Huruf pertama dari dua kata pertama nama.
  String get initials => name
      .split(' ')
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => String.fromCharCode(word.runes.first).toUpperCase())
      .join();

  @override
  List<Object?> get props => [name, email];
}
