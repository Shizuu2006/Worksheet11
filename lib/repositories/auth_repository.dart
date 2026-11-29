import 'package:supabase_flutter/supabase_flutter.dart';

/// Mengakses autentikasi Supabase: register, login, logout, sesi.
class AuthRepository {
  AuthRepository({this._client});

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  /// Mendaftarkan pemilik baru dengan email, password, nama, dan no. HP.
  /// Data `nama` dan `noHp` disimpan di `user_metadata`.
  /// Konfirmasi email aktif: user perlu memverifikasi email sebelum login.
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String nama,
    required String noHp,
  }) async {
    return _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'nama': nama,
        'no_hp': noHp,
      },
    );
  }

  /// Login dengan email dan password.
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Logout dari sesi saat ini.
  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  /// Mengembalikan sesi user saat ini, atau `null` jika belum login.
  Session? get currentSession => _supabase.auth.currentSession;

  /// Mengembalikan user saat ini, atau `null` jika belum login.
  User? get currentUser => _supabase.auth.currentUser;

  /// Apakah user sedang login.
  bool get isLoggedIn => currentUser != null;
}

