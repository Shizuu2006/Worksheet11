import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/kos_provider.dart';
import '../utils/format.dart';
import 'kos_form_screen.dart';

/// Daftar kos milik pemilik yang sedang login: aktif dan hapus sementara.
class MyKosScreen extends StatefulWidget {
  const MyKosScreen({super.key});

  @override
  State<MyKosScreen> createState() => _MyKosScreenState();
}

class _MyKosScreenState extends State<MyKosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<KosProvider>().loadMyKos();
    });
  }

  Future<void> _openForm({Kos? kos}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => KosFormScreen(kos: kos),
      ),
    );
    if (!mounted) return;
    context.read<KosProvider>().loadMyKos();
  }

  Future<void> _confirmDelete(Kos kos) async {
    final provider = context.read<KosProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus kos?'),
        content: Text(
          'Kos "${kos.nama}" akan hilang dari daftar pencari '
          'dan bisa dipulihkan dalam 7 hari.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await provider.deleteKos(kos);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Kos dipindahkan ke hapus sementara'
              : (provider.saveErrorMessage ?? 'Gagal menghapus kos'),
        ),
      ),
    );
  }

  Future<void> _restore(Kos kos) async {
    final provider = context.read<KosProvider>();
    final success = await provider.restoreKos(kos);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Kos berhasil dipulihkan'
              : (provider.saveErrorMessage ?? 'Gagal memulihkan kos'),
        ),
      ),
    );
  }

  Widget _buildList(List<Kos> items, {required bool isDeleted}) {
    final provider = context.watch<KosProvider>();

    if (provider.mineStatus == KosStatus.initial ||
        provider.mineStatus == KosStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.mineStatus == KosStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                provider.mineErrorMessage ?? 'Gagal memuat kos Anda.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => provider.loadMyKos(),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (items.isEmpty) {
      return Center(
        child: Text(
          isDeleted
              ? 'Tidak ada kos di hapus sementara'
              : 'Belum ada kos. Tekan + untuk menambah.',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadMyKos(),
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          final kos = items[index];
          return Card(
            child: ListTile(
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      kos.nama,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (kos.isPenuh && !isDeleted)
                    const Chip(label: Text('Penuh')),
                ],
              ),
              subtitle: Text(
                '${kos.area} • ${formatRupiah(kos.harga)}/bulan • '
                '${kos.kamarTersedia} kamar',
              ),
              trailing: isDeleted
                  ? TextButton(
                      onPressed: () => _restore(kos),
                      child: const Text('Pulihkan'),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () => _openForm(kos: kos),
                          child: const Text('Ubah'),
                        ),
                        TextButton(
                          onPressed: () => _confirmDelete(kos),
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kos Saya'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Aktif'),
              Tab(text: 'Hapus sementara'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Tambah kos',
          onPressed: () => _openForm(),
          child: const Icon(Icons.add),
        ),
        body: TabBarView(
          children: [
            _buildList(context.watch<KosProvider>().activeMine,
                isDeleted: false),
            _buildList(context.watch<KosProvider>().deletedMine,
                isDeleted: true),
          ],
        ),
      ),
    );
  }
}
