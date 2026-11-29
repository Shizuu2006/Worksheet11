/// Model data kos sesuai skema tabel `public.kos` di Supabase.
class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.nama,
    this.tipe = 'campur',
    required this.area,
    required this.alamat,
    required this.harga,
    this.hargaTahunan,
    this.fasilitas = const [],
    this.deskripsi,
    this.kontak,
    this.kamarTersedia = 1,
    this.deletedAt,
    this.createdAt,
  });

  final String id;
  final String ownerId;
  final String nama;
  final String tipe;
  final String area;
  final String alamat;
  final int harga;
  final int? hargaTahunan;
  final List<String> fasilitas;
  final String? deskripsi;
  final String? kontak;
  final int kamarTersedia;
  final DateTime? deletedAt;
  final DateTime? createdAt;

  /// Mengembalikan `true` jika tidak ada kamar yang tersedia.
  bool get isPenuh => kamarTersedia <= 0;

  /// Mengembalikan `true` jika kos berada di daftar hapus sementara.
  bool get isDeleted => deletedAt != null;

  /// Membuat instance [Kos] dari map hasil query Supabase.
  factory Kos.fromMap(Map<String, dynamic> map) {
    return Kos(
      id: map['id']?.toString() ?? '',
      ownerId: map['owner_id']?.toString() ?? '',
      nama: map['nama']?.toString() ?? '',
      tipe: map['tipe']?.toString() ?? 'campur',
      area: map['area']?.toString() ?? '',
      alamat: map['alamat']?.toString() ?? '',
      harga: (map['harga'] as num).toInt(),
      hargaTahunan: (map['harga_tahunan'] as num?)?.toInt(),
      fasilitas: (map['fasilitas'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
      deskripsi: map['deskripsi']?.toString(),
      kontak: map['kontak']?.toString(),
      kamarTersedia: (map['kamar_tersedia'] as num?)?.toInt() ?? 1,
      deletedAt: _parseDate(map['deleted_at']),
      createdAt: _parseDate(map['created_at']),
    );
  }

  /// Mengubah instance [Kos] menjadi map untuk insert/update ke Supabase.
  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'tipe': tipe,
      'area': area,
      'alamat': alamat,
      'harga': harga,
      'harga_tahunan': hargaTahunan,
      'fasilitas': fasilitas,
      'deskripsi': deskripsi,
      'kontak': kontak,
      'kamar_tersedia': kamarTersedia,
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}

