import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FilterFakeKosRepository extends KosRepository {
  _FilterFakeKosRepository(this._data);

  final List<Kos> _data;

  @override
  Future<List<Kos>> fetchAll({
    String? areaQuery,
    int? minHarga,
    int? maxHarga,
    KosPeriodeHarga periodeHarga = KosPeriodeHarga.bulanan,
    List<String> fasilitas = const [],
    KosSort sort = KosSort.terbaru,
  }) async {
    var result = _data.where((kos) {
      final hargaAcuan =
          periodeHarga == KosPeriodeHarga.tahunan ? kos.hargaTahunan : kos.harga;
      if (hargaAcuan == null) return false;
      if (minHarga != null && hargaAcuan < minHarga) return false;
      if (maxHarga != null && hargaAcuan > maxHarga) return false;
      for (final f in fasilitas) {
        if (!kos.fasilitas.contains(f)) return false;
      }
      return true;
    }).toList();

    switch (sort) {
      case KosSort.terbaru:
        break;
      case KosSort.termurah:
        result.sort((a, b) {
          final pa = periodeHarga == KosPeriodeHarga.tahunan
              ? (a.hargaTahunan ?? 0)
              : a.harga;
          final pb = periodeHarga == KosPeriodeHarga.tahunan
              ? (b.hargaTahunan ?? 0)
              : b.harga;
          return pa.compareTo(pb);
        });
      case KosSort.termahal:
        result.sort((a, b) {
          final pa = periodeHarga == KosPeriodeHarga.tahunan
              ? (a.hargaTahunan ?? 0)
              : a.harga;
          final pb = periodeHarga == KosPeriodeHarga.tahunan
              ? (b.hargaTahunan ?? 0)
              : b.harga;
          return pb.compareTo(pa);
        });
    }
    return result;
  }
}

void main() {
  const sampleData = [
    Kos(
      id: '1',
      ownerId: 'o1',
      nama: 'Kos Hemat',
      area: 'Singaraja',
      alamat: 'Jl. Melati',
      harga: 900000,
      hargaTahunan: 9000000,
      fasilitas: ['WiFi', 'Parkir'],
    ),
    Kos(
      id: '2',
      ownerId: 'o1',
      nama: 'Kos Eksklusif',
      area: 'Singaraja',
      alamat: 'Jl. Sudirman',
      harga: 2500000,
      hargaTahunan: 26000000,
      fasilitas: ['AC', 'Kamar mandi dalam'],
    ),
    Kos(
      id: '3',
      ownerId: 'o1',
      nama: 'Kos Pas',
      area: 'Banyuasri',
      alamat: 'Jl. Ahmad Yani',
      harga: 2000000,
      hargaTahunan: 20000000,
      fasilitas: ['WiFi', 'AC'],
    ),
  ];

  group('T08: Filter harga, fasilitas, dan urutkan (US04)', () {
    test('US04-AC1: filter harga maks Rp2.000.000 bersifat inklusif', () async {
      final provider = KosProvider(
        repository: _FilterFakeKosRepository(sampleData),
      );

      await provider.applyFilter(maxHarga: 2000000);

      final ids = provider.items.map((e) => e.id).toList();
      expect(ids, containsAll(['1', '3']));
      expect(ids, isNot(contains('2')));
    });

    test('US04-AC2: filter fasilitas WiFi hanya menampilkan kos ber-WiFi',
        () async {
      final provider = KosProvider(
        repository: _FilterFakeKosRepository(sampleData),
      );

      await provider.applyFilter(fasilitas: const ['WiFi']);

      expect(provider.items.map((e) => e.id).toList(), ['1', '3']);
    });

    test('US04-AC4: validasi menolak input huruf atau angka negatif', () {
      expect(KosProvider.validateHargaInput('abc'), isNotNull);
      expect(KosProvider.validateHargaInput('-500000'), isNotNull);
      expect(KosProvider.validateHargaInput('1500000'), isNull);
      expect(KosProvider.validateHargaInput(''), isNull);
    });

    test('US04-AC5: urutkan termurah & termahal mengikuti periode harga',
        () async {
      final provider = KosProvider(
        repository: _FilterFakeKosRepository(sampleData),
      );

      await provider.applyFilter(
        periodeHarga: KosPeriodeHarga.tahunan,
        sort: KosSort.termurah,
      );
      expect(provider.items.map((e) => e.id).toList(), ['1', '3', '2']);

      await provider.applyFilter(
        periodeHarga: KosPeriodeHarga.tahunan,
        sort: KosSort.termahal,
      );
      expect(provider.items.map((e) => e.id).toList(), ['2', '3', '1']);
    });
  });
}

