import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

void main() {
  Map<String, dynamic> dataValid() => {
        'nama': 'Kos Melati',
        'tipe': 'putri',
        'area': 'Singaraja',
        'alamat': 'Jl. Dewi Sartika No. 12',
        'harga': 900000,
        'harga_tahunan': 9500000,
        'fasilitas': ['WiFi'],
        'deskripsi': 'Dekat kampus',
        'kontak': '081234567890',
        'kamar_tersedia': 3,
      };

  group('T13: Validasi data kos (US06-AC2, US07-AC3, US09-AC3)', () {
    test('data valid diterima', () {
      expect(KosRepository.validateKosData(dataValid()), isNull);
    });

    test('nama, area, atau alamat kosong ditolak', () {
      final noNama = dataValid()..['nama'] = '  ';
      expect(KosRepository.validateKosData(noNama), isNotNull);

      final noArea = dataValid()..['area'] = '';
      expect(KosRepository.validateKosData(noArea), isNotNull);

      final noAlamat = dataValid()..['alamat'] = '';
      expect(KosRepository.validateKosData(noAlamat), isNotNull);
    });

    test('harga <= 0 dan harga tahunan <= 0 ditolak', () {
      final hargaNol = dataValid()..['harga'] = 0;
      expect(KosRepository.validateKosData(hargaNol), isNotNull);

      final hargaNegatif = dataValid()..['harga'] = -5000;
      expect(KosRepository.validateKosData(hargaNegatif), isNotNull);

      final tahunanNol = dataValid()..['harga_tahunan'] = 0;
      expect(KosRepository.validateKosData(tahunanNol), isNotNull);

      final tanpaTahunan = dataValid()..['harga_tahunan'] = null;
      expect(KosRepository.validateKosData(tanpaTahunan), isNull);
    });

    test('US09-AC3: jumlah kamar negatif ditolak, nol dibolehkan', () {
      final negatif = dataValid()..['kamar_tersedia'] = -1;
      expect(KosRepository.validateKosData(negatif), isNotNull);

      final nol = dataValid()..['kamar_tersedia'] = 0;
      expect(KosRepository.validateKosData(nol), isNull);
    });

    test('tipe di luar daftar tetap ditolak', () {
      final invalid = dataValid()..['tipe'] = 'asrama';
      expect(KosRepository.validateKosData(invalid), isNotNull);
    });
  });
}
