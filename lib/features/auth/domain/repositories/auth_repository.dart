abstract class AuthRepository {
  Future<void> login(String phone, String password);
  Future<void> register(String phone, String password, String fullName);
  Future<void> logout();
}
