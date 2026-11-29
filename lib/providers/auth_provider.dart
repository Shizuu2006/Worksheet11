import 'package:flutter/foundation.dart';

import '../repositories/auth_repository.dart';

/// Status proses autentikasi.
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

/// Mengelola state autentikasi pemilik kos.
class AuthProvider extends ChangeNotifier {
  AuthProvider({required this._repository}) {
    _checkSession();
  }

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;

  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _status == AuthStatus.authenticated;
  String? get userName => _repository.currentUser?.userMetadata?['nama'] as String?;
  String? get userEmail => _repository.currentUser?.email;

  void _checkSession() {
    if (_repository.isLoggedIn) {
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  /// Validasi email: harus ada `@` dan `.`.
  static String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email tidak boleh kosong';
    if (!email.contains('@') || !email.contains('.')) {
      return 'Format email tidak valid';
    }
    return null;
  }

  /// Validasi password: minimal 6 karakter.
  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password tidak boleh kosong';
    if (password.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  /// Validasi nama: tidak boleh kosong.
  static String? validateNama(String? value) {
    final nama = value?.trim() ?? '';
    if (nama.isEmpty) return 'Nama tidak boleh kosong';
    return null;
  }

  /// Validasi nomor HP: tidak boleh kosong.
  static String? validateNoHp(String? value) {
    final noHp = value?.trim() ?? '';
    if (noHp.isEmpty) return 'Nomor HP tidak boleh kosong';
    return null;
  }

  /// Mendaftarkan pemilik baru.
  Future<bool> register({
    required String email,
    required String password,
    required String nama,
    required String noHp,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.register(
        email: email,
        password: password,
        nama: nama,
        noHp: noHp,
      );
      // Konfirmasi email aktif: user belum authenticated sampai verifikasi.
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('register error: $e');
      _status = AuthStatus.unauthenticated;
      _errorMessage = 'Registrasi gagal. Periksa data dan coba lagi.';
      notifyListeners();
      return false;
    }
  }

  /// Login dengan email dan password.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.login(email: email, password: password);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('login error: $e');
      _status = AuthStatus.unauthenticated;
      _errorMessage = 'Email atau password salah';
      notifyListeners();
      return false;
    }
  }

  /// Logout dari sesi saat ini.
  Future<void> logout() async {
    await _repository.logout();
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }
}

