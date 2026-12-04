import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'auth_repository.dart';

enum AuthAction { signIn, register, resetPassword, signOut }

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.repository);

  final AuthRepository repository;
  bool busy = false;
  String? feedback;
  bool _disposed = false;

  Future<void> submit(AuthAction action, String email, String password) async {
    if (busy) return;
    busy = true;
    feedback = null;
    notifyListeners();

    try {
      switch (action) {
        case AuthAction.signIn:
          await repository.signIn(email, password);
        case AuthAction.register:
          await repository.register(email, password);
        case AuthAction.resetPassword:
          await repository.resetPassword(email);
          feedback = 'Si existe una cuenta para ese correo, revisa tu bandeja.';
        case AuthAction.signOut:
          await repository.signOut();
      }
    } on FirebaseAuthException catch (error) {
      feedback = switch (error.code) {
        'invalid-email' => 'Revisa el formato del correo.',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Revisa el correo y la contraseña.',
        'email-already-in-use' => 'Ya existe una cuenta con este correo.',
        'weak-password' => 'Elige una contraseña más segura.',
        'network-request-failed' =>
          'Verifica tu conexión e inténtalo de nuevo.',
        'too-many-requests' => 'Espera un momento y vuelve a intentarlo.',
        _ => 'No pudimos completar la solicitud. Inténtalo de nuevo.',
      };
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
