import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/about_screen.dart';
import 'package:kosfinder/screens/detail_screen.dart';
import 'package:kosfinder/screens/home_screen.dart';
import 'package:kosfinder/screens/kos_form_screen.dart';
import 'package:kosfinder/screens/login_screen.dart';
import 'package:kosfinder/screens/my_kos_screen.dart';
import 'package:provider/provider.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({this.loggedIn = false});

  final bool loggedIn;

  @override
  bool get isLoggedIn => loggedIn;
}

class _FakeKosRepository extends KosRepository {
  _FakeKosRepository({this.detailResult, this.mine = const []});

  final Kos? detailResult;
  final List<Kos> mine;

  @override
  Future<List<Kos>> fetchAll({
    String? areaQuery,
    int? minHarga,
    int? maxHarga,
    KosPeriodeHarga periodeHarga = KosPeriodeHarga.bulanan,
    List<String> fasilitas = const [],
    KosSort sort = KosSort.terbaru,
  }) async =>
      const [];

  @override
  Future<Kos?> fetchById(String id) async => detailResult;

  @override
  Future<List<Kos>> fetchMine({bool includeDeleted = false}) async => mine;
}

Widget _homeWithAuth({required bool loggedIn}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => KosProvider(repository: _FakeKosRepository()),
      ),
      ChangeNotifierProvider(
        create: (_) => AuthProvider(
          repository: _FakeAuthRepository(loggedIn: loggedIn),
        ),
      ),
    ],
    child: const MaterialApp(home: HomeScreen()),
  );
}

void main() {
  testWidgets('HomeScreen tampil dengan judul KosFinder dan pesan kosong', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_homeWithAuth(loggedIn: false));
    await tester.pumpAndSettle();

    expect(find.text('KosFinder'), findsOneWidget);
    expect(find.text('Belum ada kos'), findsOneWidget);
  });

  testWidgets('US05-AC5: pencari tanpa login tetap melihat daftar + tombol Login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_homeWithAuth(loggedIn: false));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextButton, 'Login'), findsOneWidget);
    expect(find.byTooltip('Kos Saya'), findsNothing);
  });

  testWidgets('US05-AC3: pemilik login melihat menu Kos Saya dan Logout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_homeWithAuth(loggedIn: true));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Kos Saya'), findsOneWidget);
    expect(find.byTooltip('Logout'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Login'), findsNothing);
  });

  testWidgets('US05-AC4: form login menolak email dan password kosong', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(repository: _FakeAuthRepository()),
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Email tidak boleh kosong'), findsOneWidget);
    expect(find.text('Password tidak boleh kosong'), findsOneWidget);
  });

  testWidgets('US06/US07: Kos Saya menampilkan tombol Ubah dan Hapus', (
    WidgetTester tester,
  ) async {
    const kos = Kos(
      id: '1',
      ownerId: 'owner-1',
      nama: 'Kos Melati',
      area: 'Singaraja',
      alamat: 'Jl. Dewi Sartika',
      harga: 900000,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => KosProvider(
          repository: _FakeKosRepository(mine: const [kos]),
        ),
        child: const MaterialApp(home: MyKosScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kos Saya'), findsOneWidget);
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Ubah'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Hapus'), findsOneWidget);
  });

  testWidgets('US09-AC3: form kos menolak nama kosong', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => KosProvider(repository: _FakeKosRepository()),
        child: const MaterialApp(home: KosFormScreen()),
      ),
    );

    final simpan = find.widgetWithText(ElevatedButton, 'Simpan Kos');
    await tester.ensureVisible(simpan);
    await tester.pumpAndSettle();
    await tester.tap(simpan);
    await tester.pump();

    expect(find.text('Nama kos tidak boleh kosong'), findsOneWidget);
  });

  testWidgets('US02-AC1: DetailScreen menampilkan info kos lengkap dan kontak', (
    WidgetTester tester,
  ) async {
    const kos = Kos(
      id: '1',
      ownerId: 'owner-1',
      nama: 'Kos Melati',
      tipe: 'putri',
      area: 'Singaraja',
      alamat: 'Jl. Dewi Sartika No. 10',
      harga: 900000,
      fasilitas: ['WiFi', 'AC'],
      kontak: '08123456789',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: DetailScreen(
          kosId: '1',
          repository: _FakeKosRepository(detailResult: kos),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Rp900.000/bulan'), findsOneWidget);
    expect(find.text('08123456789'), findsOneWidget);
    expect(find.text('Salin kontak'), findsOneWidget);
  });

  testWidgets('US02-AC2: DetailScreen menampilkan Kos tidak ditemukan bila null', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DetailScreen(
          kosId: 'tidak-ada',
          repository: _FakeKosRepository(detailResult: null),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kos tidak ditemukan'), findsOneWidget);
    expect(find.text('Kembali'), findsOneWidget);
  });

  testWidgets('US10-AC1: AboutScreen menampilkan NIM dan Nama pembuat', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AboutScreen()),
    );

    expect(find.text('2415051054 - I Kadek Agus Mertha Kusuma'), findsOneWidget);
  });
}
