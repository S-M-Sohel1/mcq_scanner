import '../provider/auth_provider.dart';

class AuthController {
  final AuthProvider provider;

  AuthController(this.provider);

  Future<bool> login(String email, String password) async {
    provider.setLoading(true);
    provider.clearError();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Mock validation
      if (email == 'a@a.com' && password == 'admin') {
        provider.setLoading(false);
        return true;
      } else {
        provider.setError('Invalid credentials');
        provider.setLoading(false);
        return false;
      }
    } catch (e) {
      provider.setError('Login failed: $e');
      provider.setLoading(false);
      return false;
    }
  }

  Future<bool> signup(
    String name,
    String email,
    String password,
    String confirmPassword,
  ) async {
    provider.setLoading(true);
    provider.clearError();

    try {
      // Validate passwords match
      if (password != confirmPassword) {
        provider.setError('Passwords do not match');
        provider.setLoading(false);
        return false;
      }

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      provider.setLoading(false);
      return true;
    } catch (e) {
      provider.setError('Signup failed: $e');
      provider.setLoading(false);
      return false;
    }
  }
}
