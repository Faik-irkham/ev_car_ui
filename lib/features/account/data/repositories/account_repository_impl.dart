import '../../../../core/error/failure.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/account_repository.dart';
import '../data_sources/account_data_source.dart';
import '../mappers/profile_mapper.dart';

class AccountRepositoryImpl implements AccountRepository {
  const AccountRepositoryImpl(this._dataSource);

  final AccountDataSource _dataSource;

  @override
  Future<UserProfile> fetchProfile() async {
    final json = await _dataSource.fetchProfile();
    try {
      return profileFromJson(json);
    } on FormatException catch (error) {
      throw InvalidDataFailure(error.message);
    }
  }
}
