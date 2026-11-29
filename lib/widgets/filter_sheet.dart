import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/kos_provider.dart';
import '../repositories/kos_repository.dart';

/// Daftar fasilitas tetap versi 1.
const List<String> kDaftarFasilitas = [
  'WiFi',
  'AC',
  'Kamar mandi dalam',
  'Parkir',
];

/// Panel bawah untuk menyaring kos berdasarkan periode, rentang harga, dan fasilitas.
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  late KosPeriodeHarga _periode;
  late Set<String> _selectedFasilitas;

  @override
  void initState() {
    super.initState();
    final provider = context.read<KosProvider>();
    _minController = TextEditingController(
      text: provider.minHarga?.toString() ?? '',
    );
    _maxController = TextEditingController(
      text: provider.maxHarga?.toString() ?? '',
    );
    _periode = provider.periodeHarga;
    _selectedFasilitas = provider.fasilitas.toSet();
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  void _apply() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final minText = _minController.text.trim();
    final maxText = _maxController.text.trim();
    final minVal = minText.isEmpty ? null : int.parse(minText);
    final maxVal = maxText.isEmpty ? null : int.parse(maxText);

    if (minVal != null && maxVal != null && minVal > maxVal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga minimum tidak boleh lebih besar dari maksimum'),
        ),
      );
      return;
    }

    context.read<KosProvider>().applyFilter(
          minHarga: minVal,
          maxHarga: maxVal,
          periodeHarga: _periode,
          fasilitas: _selectedFasilitas.toList(),
        );
    Navigator.of(context).pop();
  }

  void _reset() {
    context.read<KosProvider>().resetFilter();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Kos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Periode Harga',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Bulanan'),
                    selected: _periode == KosPeriodeHarga.bulanan,
                    onSelected: (_) {
                      setState(() => _periode = KosPeriodeHarga.bulanan);
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Tahunan'),
                    selected: _periode == KosPeriodeHarga.tahunan,
                    onSelected: (_) {
                      setState(() => _periode = KosPeriodeHarga.tahunan);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _minController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Harga Min (Rp)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          KosProvider.validateHargaInput(v ?? ''),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _maxController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Harga Maks (Rp)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          KosProvider.validateHargaInput(v ?? ''),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Fasilitas',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: kDaftarFasilitas.map((item) {
                  final selected = _selectedFasilitas.contains(item);
                  return FilterChip(
                    label: Text(item),
                    selected: selected,
                    onSelected: (value) {
                      setState(() {
                        if (value) {
                          _selectedFasilitas.add(item);
                        } else {
                          _selectedFasilitas.remove(item);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reset,
                      child: const Text('Reset filter'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _apply,
                      child: const Text('Terapkan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

