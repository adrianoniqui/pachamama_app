import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _firebaseAuth;

  FirebaseAuthRepository({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Future<void> signIn(String username, String password) async {
    try {
      // En una app real, 'username' sería un email.
      // Para este ejemplo, asumiremos que el username es un email o lo formatearemos.
      // Si el usuario ingresa solo "admin", lo convertiremos a "admin@pachamama.com" para Firebase.
      final email = username.contains('@')
          ? username
          : '$username@pachamama.com';

      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw Exception('Error de autenticación: $e');
    }
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<String?> getCurrentUserRole() async {
    // Aquí es donde la lógica se pone interesante.
    // En Firebase, los roles suelen guardarse en Firestore o en Custom Claims.
    // Por ahora, para mantenerlo simple y educativo, simularemos el rol basado en el email.
    // PASO SIGUIENTE: Leer el rol real desde Firestore.

    final user = _firebaseAuth.currentUser;
    if (user == null) return null;

    final email = user.email ?? '';
    if (email.contains('admin')) return 'admin';
    if (email.contains('cocina')) return 'cocinero';
    if (email.contains('ayudante')) return 'ayudante';
    if (email.contains('general')) return 'admin_general';

    return 'ayudante'; // Rol por defecto
  }

  // Método extra para ver el usuario actual (útil para debug)
  User? get currentUser => _firebaseAuth.currentUser;
}
