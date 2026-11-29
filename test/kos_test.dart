import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/utils/format.dart';

void main() {
  group('T01: Model Kos dan Format Rupiah (US01-AC1)', () {
    test('US01-AC1: Kos.fromMap memetakan field dan harga bertipe int', () {
      final kos = Kos.fromMap({
        'id': 'kos-1',
        'owner_id': 'owner-1',
        'nama': 'Kos Melati',
        'tipe': 'putri',
        'area': 'Singaraja',
        'alamat': 'Jl. Dewi Sartika No. 10',
        'harga': 900000,
        'harga_tahunan': 9500000,
        'fasilitas': ['WiFi', 'AC'],
        'deskripsi': 'Dekat kampus',
        'kontak': '08123456789',
        'kamar_tersedia': 2,
        'deleted_at': null,
        'created_at': '2026-11-26T08:00:00Z',
      });

      expect(kos.id, 'kos-1');
      expect(kos.ownerId, 'owner-1');
      expect(kos.nama, 'Kos Melati');
      expect(kos.tipe, 'putri');
      expect(kos.area, 'Singaraja');
      expect(kos.alamat, 'Jl. Dewi Sartika No. 10');
      expect(kos.harga, 900000);
      expect(kos.harga, isA<int>());
      expect(kos.hargaTahunan, 9500000);
      expect(kos.fasilitas, ['WiFi', 'AC']);
      expect(kos.kamarTersedia, 2);
      expect(kos.isPenuh, isFalse);
      expect(kos.isDeleted, isFalse);
      expect(kos.createdAt, isNotNull);
    });

    test('US01-AC1: Kos.toMap menghasilkan key snake_case', () {
      const kos = Kos(
        id: 'kos-2',
        ownerId: 'owner-1',
        nama: 'Kos Mawar',
        tipe: 'putra',
        area: 'Banyuasri',
        alamat: 'Jl. Ahmad Yani No. 5',
        harga: 750000,
        hargaTahunan: 8000000,
        fasilitas: ['WiFi', 'Parkir'],
        deskripsi: 'Nyaman',
        kontak: '08111222333',
        kamarTersedia: 0,
      );

      final map = kos.toMap();
      expect(map['nama'], 'Kos Mawar');
      expect(map['tipe'], 'putra');
      expect(map['harga'], 750000);
      expect(map['harga_tahunan'], 8000000);
      expect(map['fasilitas'], ['WiFi', 'Parkir']);
      expect(map['kamar_tersedia'], 0);
      expect(kos.isPenuh, isTrue);
    });

    test('US01-AC1: formatRupiah memformat angka ke Rp dengan pemisah ribuan', () {
      expect(formatRupiah(900000), 'Rp900.000');
      expect(formatRupiah(2500000), 'Rp2.500.000');
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(500), 'Rp500');
    });
  });
}

