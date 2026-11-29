import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _SearchFakeKosRepository extends KosRepository {
  _SearchFakeKosRepository(this._data);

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
    final q = areaQuery?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return _data;
    return _data
        .where((kos) => kos.area.toLowerCase().contains(q))
        .toList();
  }
}

void main() {
  const sampleData = [
    Kos(
      id: '1',
      ownerId: 'o1',
      nama: 'Kos Melati',
      area: 'Singaraja',
      alamat: 'Jl. Dewi Sartika',
      harga: 900000,
    ),
    Kos(
      id: '2',
      ownerId: 'o1',
      nama: 'Kos Mawar',
      area: 'Denpasar',
      alamat: 'Jl. Sudirman',
      harga: 1500000,
    ),
  ];

  group('T07: Pencarian area (US03-AC1, US03-AC3)', () {
    test('US03-AC1: cari "singaraja" dan "Singaraja" menghasilkan data sama',
        () async {
      final provider = KosProvider(
        repository: _SearchFakeKosRepository(sampleData),
      );

      await provider.searchArea('singaraja');
      final lowerResult = provider.items.map((e) => e.id).toList();

      await provider.searchArea('Singaraja');
      final titleResult = provider.items.map((e) => e.id).toList();

      expect(lowerResult, ['1']);
      expect(titleResult, ['1']);
      expect(lowerResult, equals(titleResult));
    });

    test('US03-AC3: mengosongkan pencarian menampilkan semua kos kembali',
        () async {
      final provider = KosProvider(
        repository: _SearchFakeKosRepository(sampleData),
      );

      await provider.searchArea('Singaraja');
      expect(provider.items.length, 1);

      await provider.searchArea('');
      expect(provider.items.length, 2);
      expect(provider.status, KosStatus.loaded);
    });
  });
}

