import '../../../../core/load/load_cubit.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/account_repository.dart';

class ProfileCubit extends LoadCubit<UserProfile> {
  ProfileCubit(AccountRepository repository) : super(repository.fetchProfile);
}
