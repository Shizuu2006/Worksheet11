import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({this.loggedIn = false, this.shouldFail = false});

  bool loggedIn;
  bool shouldFail;
  bool loggedOut = false;
  String? lastEmail;
  String? lastNama;
  String? lastNoHp;

  @override
  bool get isLoggedIn => loggedIn;

  @override
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String nama,
    required String noHp,
  }) async {
    lastEmail = email;
    lastNama = nama;
    lastNoHp = noHp;
    if (shouldFail) throw Exception('register gagal');
    return AuthResponse();
  }

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    lastEmail = email;
    if (shouldFail) throw Exception('Email atau password salah');
    loggedIn = true;
    return AuthResponse();
  }

  @override
  Future<void> logout() async {
    loggedOut = true;
    loggedIn = false;
  }
}

void main() {
  group('T11/T12: AuthProvider & validasi (US05)', () {
    test('US05-AC4: validasi email, password, nama, dan no. HP', () {
      expect(AuthProvider.validateEmail('abc'), isNotNull);
      expect(AuthProvider.validateEmail('a@b.com'), isNull);
      expect(AuthProvider.validatePassword('12345'), isNotNull);
      expect(AuthProvider.validatePassword('123456'), isNull);
      expect(AuthProvider.validateNama('  '), isNotNull);
      expect(AuthProvider.validateNoHp(''), isNotNull);
      expect(AuthProvider.validateNoHp('08123456789'), isNull);
    });

    test('US05-AC1: register berhasil menyimpan nama & no. HP', () async {
      final repo = _FakeAuthRepository();
      final provider = AuthProvider(repository: repo);

      final success = await provider.register(
        email: 'pemilik@example.com',
        password: 'rahasia123',
        nama: 'Pemilik A',
        noHp: '08123456789',
      );

      expect(success, isTrue);
      expect(repo.lastNama, 'Pemilik A');
      expect(repo.lastNoHp, '08123456789');
      // Konfirmasi email aktif: belum authenticated sampai verifikasi.
      expect(provider.status, AuthStatus.unauthenticated);
      expect(provider.errorMessage, isNull);
    });

    test('US05-AC2: login berhasil dan gagal', () async {
      final failingRepo = _FakeAuthRepository(shouldFail: true);
      final failingProvider = AuthProvider(repository: failingRepo);
      expect(
        await failingProvider.login(email: 'a@b.com', password: '123456'),
        isFalse,
      );
      expect(failingProvider.status, AuthStatus.unauthenticated);
      expect(failingProvider.errorMessage, 'Email atau password salah');

      final successProvider = AuthProvider(repository: _FakeAuthRepository());
      expect(
        await successProvider.login(email: 'a@b.com', password: '123456'),
        isTrue,
      );
      expect(successProvider.status, AuthStatus.authenticated);
    });

    test('US05-AC3: logout kembali ke mode pencari', () async {
      final repo = _FakeAuthRepository(loggedIn: true);
      final provider = AuthProvider(repository: repo);
      expect(provider.isLoggedIn, isTrue);

      await provider.logout();

      expect(repo.loggedOut, isTrue);
      expect(provider.isLoggedIn, isFalse);
      expect(provider.status, AuthStatus.unauthenticated);
    });
  });
}
