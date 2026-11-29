import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/kos_provider.dart';
import '../repositories/kos_repository.dart';
import '../widgets/filter_sheet.dart';

/// Form tambah kos baru atau ubah kos milik sendiri.
class KosFormScreen extends StatefulWidget {
  const KosFormScreen({super.key, this.kos});

  /// `null` berarti tambah kos baru.
  final Kos? kos;

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _areaController;
  late final TextEditingController _alamatController;
  late final TextEditingController _hargaController;
  late final TextEditingController _hargaTahunanController;
  late final TextEditingController _kamarController;
  late final TextEditingController _deskripsiController;
  late final TextEditingController _kontakController;
  late String _tipe;
  late Set<String> _fasilitas;

  @override
  void initState() {
    super.initState();
    final kos = widget.kos;
    _namaController = TextEditingController(text: kos?.nama ?? '');
    _areaController = TextEditingController(text: kos?.area ?? '');
    _alamatController = TextEditingController(text: kos?.alamat ?? '');
    _hargaController =
        TextEditingController(text: kos?.harga.toString() ?? '');
    _hargaTahunanController = TextEditingController(
      text: kos?.hargaTahunan?.toString() ?? '',
    );
    _kamarController =
        TextEditingController(text: kos?.kamarTersedia.toString() ?? '1');
    _deskripsiController = TextEditingController(text: kos?.deskripsi ?? '');
    _kontakController = TextEditingController(text: kos?.kontak ?? '');
    _tipe = kos?.tipe ?? 'campur';
    _fasilitas = kos?.fasilitas.toSet() ?? <String>{};
  }

  @override
  void dispose() {
    _namaController.dispose();
    _areaController.dispose();
    _alamatController.dispose();
    _hargaController.dispose();
    _hargaTahunanController.dispose();
    _kamarController.dispose();
    _deskripsiController.dispose();
    _kontakController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final provider = context.read<KosProvider>();
    final hargaTahunanText = _hargaTahunanController.text.trim();
    final deskripsi = _deskripsiController.text.trim();
    final kontak = _kontakController.text.trim();

    final data = <String, dynamic>{
      'nama': _namaController.text.trim(),
      'tipe': _tipe,
      'area': _areaController.text.trim(),
      'alamat': _alamatController.text.trim(),
      'harga': int.parse(_hargaController.text.trim()),
      'harga_tahunan':
          hargaTahunanText.isEmpty ? null : int.parse(hargaTahunanText),
      'fasilitas': _fasilitas.toList(),
      'deskripsi': deskripsi.isEmpty ? null : deskripsi,
      'kontak': kontak.isEmpty ? null : kontak,
      'kamar_tersedia': int.parse(_kamarController.text.trim()),
    };

    final success = await provider.saveKos(
      existing: widget.kos,
      data: data,
    );
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.kos == null
                ? 'Kos berhasil ditambahkan'
                : 'Kos berhasil diubah',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.saveErrorMessage ?? 'Gagal menyimpan kos',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.kos == null ? 'Tambah Kos' : 'Ubah Kos'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama kos',
                  border: OutlineInputBorder(),
                ),
                validator: KosRepository.validateNama,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _tipe,
                decoration: const InputDecoration(
                  labelText: 'Tipe',
                  border: OutlineInputBorder(),
                ),
                items: KosRepository.tipeValid
                    .map(
                      (tipe) => DropdownMenuItem(
                        value: tipe,
                        child: Text(tipe.toUpperCase()),
                      ),
                    )
                    .toList(),
                validator: KosRepository.validateTipe,
                onChanged: (value) {
                  if (value != null) setState(() => _tipe = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _areaController,
                decoration: const InputDecoration(
                  labelText: 'Area',
                  border: OutlineInputBorder(),
                ),
                validator: KosRepository.validateArea,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _alamatController,
                decoration: const InputDecoration(
                  labelText: 'Alamat',
                  border: OutlineInputBorder(),
                ),
                validator: KosRepository.validateAlamat,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hargaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga per bulan (Rp)',
                  border: OutlineInputBorder(),
                ),
                validator: KosRepository.validateHarga,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hargaTahunanController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga per tahun (Rp, opsional)',
                  border: OutlineInputBorder(),
                ),
                validator: KosRepository.validateHargaTahunan,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _kamarController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah kamar tersedia',
                  border: OutlineInputBorder(),
                ),
                validator: KosRepository.validateKamar,
              ),
              const SizedBox(height: 12),
              const Text(
                'Fasilitas',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: kDaftarFasilitas.map((item) {
                  return FilterChip(
                    label: Text(item),
                    selected: _fasilitas.contains(item),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _fasilitas.add(item);
                        } else {
                          _fasilitas.remove(item);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deskripsiController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _kontakController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Kontak WhatsApp/telepon (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              if (provider.saveErrorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  provider.saveErrorMessage!,
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: provider.isSaving ? null : _submit,
                child: provider.isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.kos == null ? 'Simpan Kos' : 'Simpan Ubahan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
