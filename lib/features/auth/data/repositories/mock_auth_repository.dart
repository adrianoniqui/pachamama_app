import '../../domain/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Future<void> signIn(String username, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (username == 'pachamama' && password == 'pachamama') {
      return;
    } else {
      throw Exception('Credenciales inválidas');
    }
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<String?> getCurrentUserRole() async {
    // In a real app, this would come from Firestore User collection
    return 'admin'; // Defaulting to admin for testing
  }
}
