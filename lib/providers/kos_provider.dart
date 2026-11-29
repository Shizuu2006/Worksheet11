import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

/// Status pemuatan daftar kos untuk UI beranda.
enum KosStatus { initial, loading, loaded, empty, error }

/// Mengelola state daftar kos (memuat, kosong, error, pencarian, filter, urutkan)
/// dan kos milik pemilik yang sedang login.
class KosProvider extends ChangeNotifier {
  KosProvider({required this._repository});

  final KosRepository _repository;

  KosStatus _status = KosStatus.initial;
  List<Kos> _items = const [];
  String? _errorMessage;
  String _areaQuery = '';
  int? _minHarga;
  int? _maxHarga;
  KosPeriodeHarga _periodeHarga = KosPeriodeHarga.bulanan;
  List<String> _fasilitas = const [];
  KosSort _sort = KosSort.terbaru;

  KosStatus _mineStatus = KosStatus.initial;
  List<Kos> _mineItems = const [];
  String? _mineErrorMessage;
  bool _isSaving = false;
  String? _saveErrorMessage;

  KosStatus get status => _status;
  List<Kos> get items => List.unmodifiable(_items);
  String? get errorMessage => _errorMessage;
  String get areaQuery => _areaQuery;
  int? get minHarga => _minHarga;
  int? get maxHarga => _maxHarga;
  KosPeriodeHarga get periodeHarga => _periodeHarga;
  List<String> get fasilitas => List.unmodifiable(_fasilitas);
  KosSort get sort => _sort;
  bool get isLoading => _status == KosStatus.loading;

  KosStatus get mineStatus => _mineStatus;
  List<Kos> get mineItems => List.unmodifiable(_mineItems);
  List<Kos> get activeMine =>
      _mineItems.where((kos) => !kos.isDeleted).toList();
  List<Kos> get deletedMine =>
      _mineItems.where((kos) => kos.isDeleted).toList();
  String? get mineErrorMessage => _mineErrorMessage;
  bool get isSaving => _isSaving;
  String? get saveErrorMessage => _saveErrorMessage;

  bool get hasActiveFilter =>
      _areaQuery.isNotEmpty ||
      _minHarga != null ||
      _maxHarga != null ||
      _fasilitas.isNotEmpty ||
      _sort != KosSort.terbaru ||
      _periodeHarga != KosPeriodeHarga.bulanan;

  /// Memvalidasi input teks harga min/maks; mengembalikan `null` jika valid.
  static String? validateHargaInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0) {
      return 'Harga harus berupa angka 0 atau lebih';
    }
    return null;
  }

  /// Mencari kos berdasarkan [query] area (kosongkan untuk menampilkan semua).
  Future<void> searchArea(String query) async {
    _areaQuery = query.trim();
    await loadKos();
  }

  /// Menerapkan filter rentang harga, fasilitas, periode, dan pengurutan.
  Future<void> applyFilter({
    int? minHarga,
    int? maxHarga,
    KosPeriodeHarga? periodeHarga,
    List<String>? fasilitas,
    KosSort? sort,
  }) async {
    _minHarga = minHarga;
    _maxHarga = maxHarga;
    if (periodeHarga != null) _periodeHarga = periodeHarga;
    if (fasilitas != null) _fasilitas = List<String>.from(fasilitas);
    if (sort != null) _sort = sort;
    await loadKos();
  }

  /// Mengembalikan semua filter dan pencarian ke kondisi awal.
  Future<void> resetFilter() async {
    _areaQuery = '';
    _minHarga = null;
    _maxHarga = null;
    _periodeHarga = KosPeriodeHarga.bulanan;
    _fasilitas = const [];
    _sort = KosSort.terbaru;
    await loadKos();
  }

  /// Memuat ulang daftar kos aktif dari repository.
  Future<void> loadKos() async {
    _status = KosStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.fetchAll(
        areaQuery: _areaQuery,
        minHarga: _minHarga,
        maxHarga: _maxHarga,
        periodeHarga: _periodeHarga,
        fasilitas: _fasilitas,
        sort: _sort,
      );
      if (result.isEmpty) {
        _items = const [];
        _status = KosStatus.empty;
      } else {
        _items = result;
        _status = KosStatus.loaded;
      }
    } catch (e) {
      debugPrint('loadKos error: $e');
      _items = const [];
      _status = KosStatus.error;
      _errorMessage = kDebugMode
          ? 'Gagal memuat daftar kos. Periksa koneksi internet Anda.\n($e)'
          : 'Gagal memuat daftar kos. Periksa koneksi internet Anda.';
    }

    notifyListeners();
  }

  /// Memuat kos milik pemilik yang sedang login (aktif dan hapus sementara).
  Future<void> loadMyKos() async {
    _mineStatus = KosStatus.loading;
    _mineErrorMessage = null;
    notifyListeners();

    try {
      _mineItems = await _repository.fetchMine(includeDeleted: true);
      _mineStatus =
          _mineItems.isEmpty ? KosStatus.empty : KosStatus.loaded;
    } catch (e) {
      debugPrint('loadMyKos error: $e');
      _mineItems = const [];
      _mineStatus = KosStatus.error;
      _mineErrorMessage = 'Gagal memuat kos Anda. Periksa koneksi internet Anda.';
    }

    notifyListeners();
  }

  /// Menambah atau mengubah kos. Form tetap mempertahankan isian bila gagal.
  Future<bool> saveKos({
    Kos? existing,
    required Map<String, dynamic> data,
  }) async {
    final validationError = KosRepository.validateKosData(data);
    if (validationError != null) {
      _saveErrorMessage = validationError;
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _saveErrorMessage = null;
    notifyListeners();

    try {
      if (existing == null) {
        await _repository.createKos(data);
      } else {
        await _repository.updateKos(existing.id, data);
      }
      await _refreshAfterChange();
      return true;
    } catch (e) {
      debugPrint('saveKos error: $e');
      _saveErrorMessage = 'Gagal menyimpan kos. Periksa koneksi internet Anda.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Memindahkan kos ke hapus sementara.
  Future<bool> deleteKos(Kos kos) async {
    _isSaving = true;
    _saveErrorMessage = null;
    notifyListeners();
    try {
      await _repository.softDeleteKos(kos.id);
      await _refreshAfterChange();
      return true;
    } catch (e) {
      debugPrint('deleteKos error: $e');
      _saveErrorMessage = 'Gagal menghapus kos. Periksa koneksi internet Anda.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Memulihkan kos dari hapus sementara.
  Future<bool> restoreKos(Kos kos) async {
    _isSaving = true;
    _saveErrorMessage = null;
    notifyListeners();
    try {
      await _repository.restoreKos(kos.id);
      await _refreshAfterChange();
      return true;
    } catch (e) {
      debugPrint('restoreKos error: $e');
      _saveErrorMessage = 'Gagal memulihkan kos. Periksa koneksi internet Anda.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> _refreshAfterChange() async {
    await loadKos();
    await loadMyKos();
  }
}
