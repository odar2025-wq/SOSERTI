import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:gestion_inventarios_soserti/servicios/auth_service.dart';
import 'package:gestion_inventarios_soserti/servicios/seed_service.dart';

class AuthController with ChangeNotifier {
  final AuthService _authService;
  final SeedService _seedService;
  StreamSubscription<User?>? _userSubscription;
  User? _user;

  bool _cargando = true;

  User? get user => _user;
  bool get cargando => _cargando;
  bool get logueado => _user != null;

  AuthController(this._authService, this._seedService) {
    _initialize();
  }

  Future<void> _initialize() async {
    await _seedService.seedDatabase();
    _userSubscription = _authService.user.listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? user) {
    _user = user;

    if (_cargando) {
      _cargando = false;
    }

    notifyListeners();
  }

  Future<String?> signInWithEmail(String email, String password) async {
    final success = await _authService.signIn(email, password);
    return success ? null : 'Error al iniciar sesión. Revisa tus credenciales.';
  }

  Future<String?> signUpWithEmail(String email, String password) async {
    final success = await _authService.signUp(email, password);
    return success ? null : 'Error al registrarse. Inténtalo de nuevo.';
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}
