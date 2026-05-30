import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

class AppProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  AuthStatus _status = AuthStatus.loading;
  String? _errorMessage;

  UserModel? get user => _user;
  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isAdmin => _user?.isAdmin ?? false;

  AppProvider() {
    _init();
  }

  Future<void> _init() async {
    _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser == null) {
        _user = null;
        _status = AuthStatus.unauthenticated;
      } else {
        _user = await _authService.getCurrentUserModel();
        _status = _user != null
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated;
      }
      notifyListeners();
    });
  }

  Future<bool> signIn(String email, String password) async {
    _errorMessage = null;
    _status = AuthStatus.loading;
    notifyListeners();
    try {
      _user = await _authService.signIn(email, password);
      _status = _user != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
      notifyListeners();
      return _user != null;
    } on Exception catch (e) {
      _errorMessage = _parseError(e.toString());
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> refreshUser() async {
    final updated = await _authService.getCurrentUserModel();
    if (updated != null) {
      _user = updated;
      notifyListeners();
    }
  }

  String _parseError(String raw) {
    if (raw.contains('user-not-found')) return 'Usuario no encontrado';
    if (raw.contains('wrong-password')) return 'Contraseña incorrecta';
    if (raw.contains('invalid-email')) return 'Email inválido';
    if (raw.contains('user-disabled')) return 'Usuario deshabilitado';
    if (raw.contains('network-request-failed')) return 'Sin conexión a internet';
    return 'Error al iniciar sesión';
  }
}
