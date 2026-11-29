import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Periode harga yang dipakai sebagai acuan filter dan pengurutan.
enum KosPeriodeHarga { bulanan, tahunan }

/// Opsi pengurutan daftar kos.
enum KosSort { terbaru, termurah, termahal }

/// Mengakses data kos di tabel `public.kos` pada Supabase.
class KosRepository {
  KosRepository({this._client});

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  static const List<String> tipeValid = ['putra', 'putri', 'campur'];

  /// Validasi teks yang dipakai form tambah/ubah kos.
  static String? validateNama(String? value) {
    if ((value ?? '').trim().isEmpty) return 'Nama kos tidak boleh kosong';
    return null;
  }

  static String? validateArea(String? value) {
    if ((value ?? '').trim().isEmpty) return 'Area tidak boleh kosong';
    return null;
  }

  static String? validateAlamat(String? value) {
    if ((value ?? '').trim().isEmpty) return 'Alamat tidak boleh kosong';
    return null;
  }

  static String? validateTipe(String? value) {
    if (!tipeValid.contains(value)) return 'Tipe kos tidak valid';
    return null;
  }

  static String? validateHarga(String? raw) {
    final parsed = int.tryParse((raw ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return 'Harga per bulan harus angka lebih dari 0';
    }
    return null;
  }

  static String? validateHargaTahunan(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) {
      return 'Harga tahunan harus angka lebih dari 0';
    }
    return null;
  }

  static String? validateKamar(String? raw) {
    final parsed = int.tryParse((raw ?? '').trim());
    if (parsed == null || parsed < 0) {
      return 'Jumlah kamar harus 0 atau lebih';
    }
    return null;
  }

  /// Memvalidasi seluruh data sebelum disimpan. `null` berarti valid.
  static String? validateKosData(Map<String, dynamic> data) {
    final namaError = validateNama(data['nama'] as String?);
    if (namaError != null) return namaError;

    final tipeError = validateTipe(data['tipe'] as String?);
    if (tipeError != null) return tipeError;

    final areaError = validateArea(data['area'] as String?);
    if (areaError != null) return areaError;

    final alamatError = validateAlamat(data['alamat'] as String?);
    if (alamatError != null) return alamatError;

    final harga = data['harga'];
    final hargaError = validateHarga(
      harga is num ? harga.toInt().toString() : harga?.toString(),
    );
    if (hargaError != null) return hargaError;

    final tahunan = data['harga_tahunan'];
    if (tahunan != null) {
      final tahunanError = validateHargaTahunan(
        tahunan is num ? tahunan.toInt().toString() : tahunan.toString(),
      );
      if (tahunanError != null) return tahunanError;
    }

    final kamar = data['kamar_tersedia'];
    final kamarError = validateKamar(
      kamar is num ? kamar.toInt().toString() : kamar?.toString(),
    );
    if (kamarError != null) return kamarError;

    return null;
  }

  /// Mengambil semua kos aktif (`deleted_at is null`) sesuai pencarian, filter, dan urutan.
  Future<List<Kos>> fetchAll({
    String? areaQuery,
    int? minHarga,
    int? maxHarga,
    KosPeriodeHarga periodeHarga = KosPeriodeHarga.bulanan,
    List<String> fasilitas = const [],
    KosSort sort = KosSort.terbaru,
  }) async {
    var query = _supabase
        .from('kos')
        .select()
        .isFilter('deleted_at', null);

    final trimmedArea = areaQuery?.trim();
    if (trimmedArea != null && trimmedArea.isNotEmpty) {
      query = query.ilike('area', '%$trimmedArea%');
    }

    final priceColumn =
        periodeHarga == KosPeriodeHarga.tahunan ? 'harga_tahunan' : 'harga';

    if (minHarga != null) {
      query = query.gte(priceColumn, minHarga);
    }
    if (maxHarga != null) {
      query = query.lte(priceColumn, maxHarga);
    }
    if (fasilitas.isNotEmpty) {
      query = query.contains('fasilitas', fasilitas);
    }

    final orderedQuery = switch (sort) {
      KosSort.terbaru => query.order('created_at', ascending: false),
      KosSort.termurah => query.order(priceColumn, ascending: true),
      KosSort.termahal => query.order(priceColumn, ascending: false),
    };

    final response = await orderedQuery;

    return (response as List<dynamic>)
        .map((row) => Kos.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  /// Mengambil satu kos aktif berdasarkan [id], atau `null` jika tidak ditemukan.
  Future<Kos?> fetchById(String id) async {
    final response = await _supabase
        .from('kos')
        .select()
        .eq('id', id)
        .isFilter('deleted_at', null)
        .maybeSingle();

    if (response == null) return null;
    return Kos.fromMap(Map<String, dynamic>.from(response));
  }

  /// Mengambil kos milik pengguna yang sedang login.
  /// RLS hanya mengembalikan kos aktif dan kos hapus sementara < 7 hari.
  Future<List<Kos>> fetchMine({bool includeDeleted = false}) async {
    final ownerId = _requireUserId();
    final response = await _supabase
        .from('kos')
        .select()
        .eq('owner_id', ownerId)
        .order('created_at', ascending: false);

    final result = (response as List<dynamic>)
        .map((row) => Kos.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();

    if (includeDeleted) return result;
    return result.where((kos) => !kos.isDeleted).toList();
  }

  /// Menambah kos baru dengan `owner_id` = pengguna yang sedang login.
  Future<Kos> createKos(Map<String, dynamic> data) async {
    final ownerId = _requireUserId();
    final payload = Map<String, dynamic>.from(data)..['owner_id'] = ownerId;
    final response = await _supabase
        .from('kos')
        .insert(payload)
        .select()
        .single();
    return Kos.fromMap(Map<String, dynamic>.from(response));
  }

  /// Mengubah kos milik sendiri. RLS menolak kos milik pemilik lain.
  Future<Kos> updateKos(String id, Map<String, dynamic> data) async {
    final response = await _supabase
        .from('kos')
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return Kos.fromMap(Map<String, dynamic>.from(response));
  }

  /// Hapus sementara: mengisi `deleted_at` agar hilang dari daftar publik.
  Future<void> softDeleteKos(String id) async {
    await updateKos(id, {'deleted_at': DateTime.now().toUtc().toIso8601String()});
  }

  /// Memulihkan kos dari hapus sementara.
  Future<void> restoreKos(String id) async {
    await updateKos(id, {'deleted_at': null});
  }

  String _requireUserId() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Harus login untuk mengelola kos');
    }
    return userId;
  }
}
