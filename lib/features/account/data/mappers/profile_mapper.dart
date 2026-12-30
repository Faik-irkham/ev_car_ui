import '../../domain/entities/user_profile.dart';

/// Melempar [FormatException] bila ada field yang hilang atau salah tipe.
UserProfile profileFromJson(Map<String, dynamic> json) {
  if (json case {'name': final String name, 'email': final String email}) {
    return UserProfile(name: name, email: email);
  }
  throw const FormatException('Data profil tidak lengkap');
}
