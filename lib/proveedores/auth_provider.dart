import 'package:flutter/material.dart';
import '../servicios/auth_service.dart';
import '../modelos/usuario.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService;

  Usuario? get usuario => _authService.usuario;
  // Corregido: La forma correcta de verificar si el usuario está logueado
  bool get isLoggedIn => _authService.usuario != null;

  AuthProvider(this._authService) {
    // Escucha los cambios en AuthService para notificar a sus propios listeners
    _authService.addListener(notifyListeners);
  }

  @override
  void dispose() {
    _authService.removeListener(notifyListeners);
    super.dispose();
  }

  // Delegamos los métodos de autenticación a AuthService
  Future<Usuario?> signInWithGoogle() {
    return _authService.signInWithGoogle();
  }

  Future<Usuario?> registerWithEmail(String email, String password, String displayName) {
    return _authService.registerWithEmail(email, password, displayName);
  }

  Future<Usuario?> signInWithEmail(String email, String password) {
    return _authService.signInWithEmail(email, password);
  }

  Future<void> signOut() {
    return _authService.signOut();
  }
}
