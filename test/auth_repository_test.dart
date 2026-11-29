import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('T10: AuthRepository (US05-AC1, US05-AC2)', () {
    test('memakai client yang disuntik dan session awalnya null', () {
      final client = SupabaseClient(
        'https://example.supabase.co',
        'placeholder-untuk-test',
      );
      final repository = AuthRepository(client: client);

      expect(repository.currentSession, isNull);
      expect(repository.currentUser, isNull);
      expect(repository.isLoggedIn, isFalse);
    });
  });
}
