import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

Kos _withDeletedAt(Kos kos, DateTime? deletedAt) {
  return Kos(
    id: kos.id,
    ownerId: kos.ownerId,
    nama: kos.nama,
    tipe: kos.tipe,
    area: kos.area,
    alamat: kos.alamat,
    harga: kos.harga,
    hargaTahunan: kos.hargaTahunan,
    fasilitas: kos.fasilitas,
    deskripsi: kos.deskripsi,
    kontak: kos.kontak,
    kamarTersedia: kos.kamarTersedia,
    deletedAt: deletedAt,
    createdAt: kos.createdAt,
  );
}

class FakeKosRepository extends KosRepository {
  FakeKosRepository({
    this.result = const [],
    this.shouldThrow = false,
    List<Kos>? mine,
  }) : _mine = List<Kos>.from(mine ?? const []);

  final List<Kos> result;
  final bool shouldThrow;
  List<Kos> _mine;
  Map<String, dynamic>? createdData;
  Map<String, dynamic>? updatedData;
  String? updatedId;
  final List<String> softDeletedIds = [];
  final List<String> restoredIds = [];

  @override
  Future<List<Kos>> fetchAll({
    String? areaQuery,
    int? minHarga,
    int? maxHarga,
    KosPeriodeHarga periodeHarga = KosPeriodeHarga.bulanan,
    List<String> fasilitas = const [],
    KosSort sort = KosSort.terbaru,
  }) async {
    if (shouldThrow) throw Exception('Koneksi gagal');
    return result;
  }

  @override
  Future<List<Kos>> fetchMine({bool includeDeleted = false}) async {
    if (shouldThrow) throw Exception('Koneksi gagal');
    if (includeDeleted) return List<Kos>.from(_mine);
    return _mine.where((kos) => !kos.isDeleted).toList();
  }

  @override
  Future<Kos> createKos(Map<String, dynamic> data) async {
    if (shouldThrow) throw Exception('Koneksi gagal');
    createdData = data;
    final kos = Kos(
      id: 'baru',
      ownerId: 'owner-1',
      nama: data['nama'] as String,
      tipe: data['tipe'] as String,
      area: data['area'] as String,
      alamat: data['alamat'] as String,
      harga: data['harga'] as int,
      hargaTahunan: data['harga_tahunan'] as int?,
      fasilitas: List<String>.from(data['fasilitas'] as List? ?? const []),
      kamarTersedia: data['kamar_tersedia'] as int,
    );
    _mine.add(kos);
    return kos;
  }

  @override
  Future<Kos> updateKos(String id, Map<String, dynamic> data) async {
    if (shouldThrow) throw Exception('Koneksi gagal');
    updatedId = id;
    updatedData = data;
    return _mine.firstWhere((kos) => kos.id == id);
  }

  @override
  Future<void> softDeleteKos(String id) async {
    if (shouldThrow) throw Exception('Koneksi gagal');
    softDeletedIds.add(id);
    _mine = _mine
        .map(
          (kos) => kos.id == id
              ? _withDeletedAt(kos, DateTime.now())
              : kos,
        )
        .toList();
  }

  @override
  Future<void> restoreKos(String id) async {
    if (shouldThrow) throw Exception('Koneksi gagal');
    restoredIds.add(id);
    _mine = _mine
        .map((kos) => kos.id == id ? _withDeletedAt(kos, null) : kos)
        .toList();
  }
}

Map<String, dynamic> _dataValid() => {
      'nama': 'Kos Baru',
      'tipe': 'putri',
      'area': 'Singaraja',
      'alamat': 'Jl. Melati No. 1',
      'harga': 900000,
      'harga_tahunan': null,
      'fasilitas': const ['WiFi'],
      'deskripsi': null,
      'kontak': '081234567890',
      'kamar_tersedia': 2,
    };

void main() {
  group('T03: KosProvider 3 state (US01-AC1, US01-AC2, US01-AC3)', () {
    test('US01-AC1: state loading lalu loaded saat data tersedia', () async {
      final repo = FakeKosRepository(
        result: const [
          Kos(
            id: '1',
            ownerId: 'owner-1',
            nama: 'Kos Melati',
            area: 'Singaraja',
            alamat: 'Jl. Dewi Sartika',
            harga: 900000,
          ),
        ],
      );
      final provider = KosProvider(repository: repo);
      final states = <KosStatus>[];
      provider.addListener(() => states.add(provider.status));

      await provider.loadKos();

      expect(states, [KosStatus.loading, KosStatus.loaded]);
      expect(provider.items.length, 1);
      expect(provider.items.first.nama, 'Kos Melati');
      expect(provider.errorMessage, isNull);
    });

    test('US01-AC2: state loading lalu empty saat data kosong', () async {
      final provider = KosProvider(repository: FakeKosRepository(result: []));
      final states = <KosStatus>[];
      provider.addListener(() => states.add(provider.status));

      await provider.loadKos();

      expect(states, [KosStatus.loading, KosStatus.empty]);
      expect(provider.items, isEmpty);
      expect(provider.errorMessage, isNull);
    });

    test('US01-AC3: state loading lalu error saat fetchAll gagal', () async {
      final provider = KosProvider(
        repository: FakeKosRepository(shouldThrow: true),
      );
      final states = <KosStatus>[];
      provider.addListener(() => states.add(provider.status));

      await provider.loadKos();

      expect(states, [KosStatus.loading, KosStatus.error]);
      expect(provider.items, isEmpty);
      expect(provider.errorMessage, isNotNull);
    });
  });

  group('T14-T17: Kelola kos milik sendiri (US06-AC1, US07-AC1, US08)', () {
    const kosAktif = Kos(
      id: '1',
      ownerId: 'owner-1',
      nama: 'Kos Melati',
      area: 'Singaraja',
      alamat: 'Jl. Dewi Sartika',
      harga: 900000,
    );
    final kosDeleted = _withDeletedAt(
      const Kos(
        id: '2',
        ownerId: 'owner-1',
        nama: 'Kos Lama',
        area: 'Denpasar',
        alamat: 'Jl. Sudirman',
        harga: 750000,
      ),
      DateTime.now(),
    );

    test('loadMyKos memisahkan kos aktif dan hapus sementara', () async {
      final provider = KosProvider(
        repository: FakeKosRepository(mine: [kosAktif, kosDeleted]),
      );

      await provider.loadMyKos();

      expect(provider.mineStatus, KosStatus.loaded);
      expect(provider.activeMine.map((e) => e.id), ['1']);
      expect(provider.deletedMine.map((e) => e.id), ['2']);
    });

    test('US06-AC1: tambah kos valid tersimpan', () async {
      final repo = FakeKosRepository();
      final provider = KosProvider(repository: repo);

      final success = await provider.saveKos(data: _dataValid());

      expect(success, isTrue);
      expect(repo.createdData?['nama'], 'Kos Baru');
      expect(provider.activeMine.map((e) => e.id), ['baru']);
      expect(provider.mineStatus, KosStatus.loaded);
    });

    test('US06-AC2 & US09-AC3: data invalid ditolak sebelum disimpan',
        () async {
      final repo = FakeKosRepository();
      final provider = KosProvider(repository: repo);
      final data = _dataValid()
        ..['nama'] = ''
        ..['kamar_tersedia'] = -1;

      final success = await provider.saveKos(data: data);

      expect(success, isFalse);
      expect(repo.createdData, isNull);
      expect(provider.saveErrorMessage, isNotNull);
    });

    test('US07-AC1: ubah kos milik sendiri', () async {
      final repo = FakeKosRepository(mine: [kosAktif]);
      final provider = KosProvider(repository: repo);

      final success = await provider.saveKos(
        existing: kosAktif,
        data: _dataValid()..['harga'] = 1000000,
      );

      expect(success, isTrue);
      expect(repo.updatedId, '1');
      expect(repo.updatedData?['harga'], 1000000);
    });

    test('US06-AC4: gagal menyimpan menampilkan pesan', () async {
      final provider = KosProvider(
        repository: FakeKosRepository(shouldThrow: true),
      );

      final success = await provider.saveKos(data: _dataValid());

      expect(success, isFalse);
      expect(provider.saveErrorMessage, isNotNull);
      expect(provider.isSaving, isFalse);
    });

    test('US08-AC1 & US08-AC4: hapus sementara lalu pulihkan', () async {
      final repo = FakeKosRepository(mine: [kosAktif]);
      final provider = KosProvider(repository: repo);
      await provider.loadMyKos();

      expect(await provider.deleteKos(kosAktif), isTrue);
      expect(provider.activeMine, isEmpty);
      expect(provider.deletedMine.map((e) => e.id), ['1']);
      expect(repo.softDeletedIds, ['1']);

      expect(await provider.restoreKos(provider.deletedMine.first), isTrue);
      expect(provider.activeMine.map((e) => e.id), ['1']);
      expect(provider.deletedMine, isEmpty);
      expect(repo.restoredIds, ['1']);
    });
  });
}
