import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource dataSource;

  AuthRepositoryImpl(this.dataSource);

  @override
  Stream<AppUser?> authStateChanges() {
    return dataSource.authStateChanges().map(
          (user) =>
              user == null ? null : AppUser(uid: user.uid, email: user.email!),
        );
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = await dataSource.signIn(email, password);
    return AppUser(uid: user.uid, email: user.email!);
  }

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
  }) async {
    final user = await dataSource.signUp(email, password);
    return AppUser(uid: user.uid, email: user.email!);
  }

  @override
  Future<void> signOut() {
    return dataSource.signOut();
  }
}
