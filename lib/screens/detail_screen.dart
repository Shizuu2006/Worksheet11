import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';
import '../utils/format.dart';

/// Layar detail informasi kos untuk pencari.
class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.kosId,
    this.initialKos,
    this.repository,
  });

  final String kosId;
  final Kos? initialKos;
  final KosRepository? repository;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final KosRepository _repository;
  Kos? _kos;
  bool _isLoading = true;
  bool _notFound = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? KosRepository();
    _kos = widget.initialKos;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = _kos == null;
      _notFound = false;
      _errorMessage = null;
    });

    try {
      final result = await _repository.fetchById(widget.kosId);
      if (!mounted) return;
      if (result == null) {
        setState(() {
          _kos = null;
          _notFound = true;
          _isLoading = false;
        });
      } else {
        setState(() {
          _kos = result;
          _notFound = false;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_kos == null) {
          _errorMessage = 'Gagal memuat detail kos. Periksa koneksi internet.';
        }
      });
    }
  }

  Future<void> _copyKontak(String kontak) async {
    await Clipboard.setData(ClipboardData(text: kontak));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nomor kontak disalin')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Kos')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_notFound) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Kos tidak ditemukan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null || _kos == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage ?? 'Gagal memuat detail kos.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadDetail,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final kos = _kos!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  kos.nama,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              Chip(label: Text(kos.tipe.toUpperCase())),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${formatRupiah(kos.harga)}/bulan',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          if (kos.hargaTahunan != null) ...[
            const SizedBox(height: 4),
            Text(
              '${formatRupiah(kos.hargaTahunan!)}/tahun',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
          const SizedBox(height: 12),
          Text(
            kos.isPenuh
                ? 'Ketersediaan: Penuh'
                : 'Ketersediaan: ${kos.kamarTersedia} kamar tersedia',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: kos.isPenuh ? Colors.red.shade700 : Colors.green.shade700,
            ),
          ),
          const Divider(height: 24),
          _InfoRow(label: 'Area', value: kos.area),
          const SizedBox(height: 8),
          _InfoRow(label: 'Alamat', value: kos.alamat),
          const Divider(height: 24),
          const Text(
            'Fasilitas',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          if (kos.fasilitas.isEmpty)
            const Text('Tidak ada fasilitas tercatat')
          else
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: kos.fasilitas
                  .map((item) => Chip(label: Text(item)))
                  .toList(),
            ),
          if (kos.deskripsi != null && kos.deskripsi!.trim().isNotEmpty) ...[
            const Divider(height: 24),
            const Text(
              'Deskripsi',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(kos.deskripsi!),
          ],
          const Divider(height: 24),
          const Text(
            'Kontak Pemilik',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          if (kos.kontak == null || kos.kontak!.trim().isEmpty)
            const Text('Nomor kontak belum tersedia')
          else
            Row(
              children: [
                Expanded(
                  child: Text(
                    kos.kontak!,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _copyKontak(kos.kontak!),
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Salin kontak'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(value),
      ],
    );
  }
}

