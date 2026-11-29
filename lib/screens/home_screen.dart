import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../repositories/kos_repository.dart';
import '../utils/format.dart';
import '../widgets/filter_sheet.dart';
import 'detail_screen.dart';

/// Layar Beranda yang menampilkan daftar kos, pencarian area, filter, dan urutkan.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<KosProvider>().loadKos();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const FilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          IconButton(
            onPressed: provider.isLoading ? null : () => provider.loadKos(),
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
          if (auth.isLoggedIn) ...[
            IconButton(
              tooltip: 'Kos Saya',
              icon: const Icon(Icons.home_work_outlined),
              onPressed: () async {
                await Navigator.of(context).pushNamed('/my-kos');
                if (!context.mounted) return;
                context.read<KosProvider>().loadKos();
              },
            ),
            IconButton(
              tooltip: 'Logout',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await context.read<AuthProvider>().logout();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Anda telah keluar')),
                );
              },
            ),
          ] else
            TextButton.icon(
              onPressed: () async {
                await Navigator.of(context).pushNamed('/login');
                if (!context.mounted) return;
                context.read<KosProvider>().loadKos();
              },
              icon: const Icon(Icons.login, size: 18),
              label: const Text('Login'),
            ),
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed('/about'),
            tooltip: 'About',
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari area (mis. Singaraja)...',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                              provider.searchArea('');
                            },
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (value) => provider.searchArea(value),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _openFilterSheet,
                      icon: const Icon(Icons.filter_list, size: 18),
                      label: const Text('Filter'),
                    ),
                    const Spacer(),
                    const Text('Urutkan: '),
                    DropdownButton<KosSort>(
                      value: provider.sort,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(
                          value: KosSort.terbaru,
                          child: Text('Terbaru'),
                        ),
                        DropdownMenuItem(
                          value: KosSort.termurah,
                          child: Text('Termurah'),
                        ),
                        DropdownMenuItem(
                          value: KosSort.termahal,
                          child: Text('Termahal'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          provider.applyFilter(sort: value);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(provider)),
        ],
      ),
    );
  }

  Widget _buildBody(KosProvider provider) {
    switch (provider.status) {
      case KosStatus.initial:
      case KosStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case KosStatus.empty:
        if (provider.hasActiveFilter) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Tidak ada kos yang cocok'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                      provider.resetFilter();
                    },
                    child: const Text('Reset filter'),
                  ),
                ],
              ),
            ),
          );
        }
        return const Center(
          child: Text('Belum ada kos'),
        );
      case KosStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  provider.errorMessage ?? 'Gagal memuat daftar kos.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => provider.loadKos(),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
      case KosStatus.loaded:
        return RefreshIndicator(
          onRefresh: () => provider.loadKos(),
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: provider.items.length,
            itemBuilder: (context, index) => _KosCard(kos: provider.items[index]),
          ),
        );
    }
  }
}

class _KosCard extends StatelessWidget {
  const _KosCard({required this.kos});

  final Kos kos;

  @override
  Widget build(BuildContext context) {
    final hargaText = kos.hargaTahunan != null
        ? '${formatRupiah(kos.harga)}/bulan • ${formatRupiah(kos.hargaTahunan!)}/tahun'
        : '${formatRupiah(kos.harga)}/bulan';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DetailScreen(
                kosId: kos.id,
                initialKos: kos,
              ),
            ),
          );
          if (context.mounted) context.read<KosProvider>().loadKos();
        },
        title: Row(
          children: [
            Expanded(
              child: Text(
                kos.nama,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (kos.isPenuh)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Penuh',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red.shade900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${kos.tipe.toUpperCase()} • ${kos.area}'),
              const SizedBox(height: 2),
              Text(
                hargaText,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
