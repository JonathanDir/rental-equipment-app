import 'package:flutter/material.dart';

import '../data/equipment_repository.dart';
import '../models/equipment.dart';
import '../models/rental_booking.dart';
import '../utils/formatters.dart';
import '../widgets/equipment_card.dart';
import 'add_equipment_screen.dart';
import 'equipment_detail_screen.dart';

class EquipmentListScreen extends StatefulWidget {
  const EquipmentListScreen({super.key});

  @override
  State<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends State<EquipmentListScreen> {
  final EquipmentRepository _repository = EquipmentRepository();
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _catalogKey = GlobalKey();
  final GlobalKey _howToKey = GlobalKey();
  String _query = '';
  String _category = 'Semua';

  List<String> get _categories => [
        'Semua',
        ..._repository.items.map((item) => item.category).toSet(),
      ];

  List<Equipment> get _visibleItems => _repository.items.where((item) {
        final matchesCategory =
            _category == 'Semua' || item.category == _category;
        final query = _query.trim().toLowerCase();
        final matchesQuery = query.isEmpty ||
            item.name.toLowerCase().contains(query) ||
            item.category.toLowerCase().contains(query) ||
            item.description.toLowerCase().contains(query);
        return matchesCategory && matchesQuery;
      }).toList();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openDetail(Equipment item) async {
    final booking = await Navigator.of(context).push<RentalBooking>(
      MaterialPageRoute(builder: (_) => EquipmentDetailScreen(equipment: item)),
    );
    if (!mounted || booking == null) return;
    _repository.markUnavailable(booking.equipmentId);
    setState(() {});
    final equipment = _repository.findById(booking.equipmentId);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.check_circle_outline,
            color: Theme.of(context).colorScheme.primary, size: 34),
        title: const Text('Data booking dicatat'),
        content: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              _bookingLine('Penyewa', booking.customerName),
              _bookingLine('Barang sewa', equipment?.name ?? 'Perlengkapan'),
              _bookingLine(
                  'Tanggal pinjam', _formatBookingDate(booking.startDate)),
              _bookingLine(
                  'Tanggal kembali', _formatBookingDate(booking.endDate)),
              _bookingLine('Lama sewa', '${booking.nights} malam'),
              _bookingLine('WhatsApp', booking.whatsapp),
              _bookingLine('Alamat', booking.address),
              const Divider(height: 22),
              _bookingLine('Total perkiraan', formatRupiah(booking.totalPrice)),
              const SizedBox(height: 8),
              Text(
                  'Catatan: aplikasi demo belum memproses pembayaran atau menyimpan data setelah ditutup.',
                  style: Theme.of(context).textTheme.bodySmall),
            ])),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Selesai'))
        ],
      ),
    );
  }

  Future<void> _addEquipment() async {
    final item = await Navigator.of(context).push<Equipment>(
      MaterialPageRoute(builder: (_) => const AddEquipmentScreen()),
    );
    if (!mounted || item == null) return;
    setState(() {
      _repository.add(item);
      _category = 'Semua';
      _query = '';
      _searchController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.name} ditambahkan ke katalog.')),
    );
  }

  void _scrollToCatalog() {
    _scrollTo(_catalogKey);
  }

  void _scrollToHowTo() => _scrollTo(_howToKey);

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 300),
        alignment: 0.08,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wideAppBar = MediaQuery.sizeOf(context).width >= 600;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 20,
        title: Row(children: [
          Image.asset('assets/images/sabana-logo.png',
              width: 46, height: 46, fit: BoxFit.contain),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('SABANA OUTDOOR',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800, letterSpacing: .3)),
              Text('GROUP · BAWANG',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(letterSpacing: 1.1)),
            ],
          ),
        ]),
        actions: [
          if (MediaQuery.sizeOf(context).width >= 1024) ...[
            TextButton(
                onPressed: _scrollToCatalog, child: const Text('Katalog')),
            TextButton(
                onPressed: _scrollToHowTo, child: const Text('Cara sewa')),
            const SizedBox(width: 10),
          ],
          if (wideAppBar)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: FilledButton.tonalIcon(
                onPressed: _addEquipment,
                icon: const Icon(Icons.add),
                label: const Text('Tambah alat'),
              ),
            )
          else
            IconButton(
              tooltip: 'Tambah alat',
              onPressed: _addEquipment,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) =>
              _buildCatalog(constraints.maxWidth),
        ),
      ),
    );
  }

  Widget _buildCatalog(double width) {
    final items = _visibleItems;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.4;
    final columns = width >= 1320
        ? 4
        : width >= 1024
            ? 3
            : width >= 600
                ? 2
                : 1;
    final pagePadding = width < 600
        ? 16.0
        : width < 1024
            ? 24.0
            : 36.0;
    final itemExtent = columns == 1
        ? (largeText ? 430.0 : 350.0)
        : (largeText ? 450.0 : 390.0);

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(pagePadding, 22, pagePadding, 28),
                child: _HeroBanner(
                  height: width < 600
                      ? (largeText ? 350 : 235)
                      : (largeText ? 320 : 270),
                  onCatalogTap: _scrollToCatalog,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: pagePadding),
                child: _CatalogToolbar(
                  itemCount: items.length,
                  totalCount: _repository.items.length,
                  controller: _searchController,
                  query: _query,
                  onQueryChanged: (value) => setState(() => _query = value),
                  onClearSearch: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
              ),
              SizedBox(
                height: 58,
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(pagePadding, 14, pagePadding, 4),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    return ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    );
                  },
                ),
              ),
              Padding(
                key: _catalogKey,
                padding: EdgeInsets.fromLTRB(pagePadding, 18, pagePadding, 8),
                child: Row(children: [
                  Expanded(
                    child: Text(
                      _query.isEmpty && _category == 'Semua'
                          ? 'Katalog perlengkapan'
                          : 'Hasil pencarian',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text('${items.length} dari ${_repository.items.length} alat',
                      style: Theme.of(context).textTheme.bodyMedium),
                ]),
              ),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(48),
                  child: Column(children: [
                    Icon(Icons.search_off, size: 38),
                    SizedBox(height: 12),
                    Text('Perlengkapan tidak ditemukan'),
                    SizedBox(height: 4),
                    Text('Coba kata kunci atau kategori lain.'),
                  ]),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                      pagePadding - 8, 4, pagePadding - 8, 44),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisExtent: itemExtent,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) => EquipmentCard(
                    equipment: items[index],
                    onTap: () => _openDetail(items[index]),
                  ),
                ),
              Padding(
                key: _howToKey,
                padding: EdgeInsets.fromLTRB(pagePadding, 12, pagePadding, 36),
                child: _HowToRent(width: width),
              ),
              const _SiteFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _bookingLine(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 125, child: Text(label)),
        const Text(': '),
        Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
    );

String _formatBookingDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.height, required this.onCatalogTap});
  final double height;
  final VoidCallback onCatalogTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: height,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset('assets/images/hero-camp.jpg', fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xD90F2118),
                  Color(0x9012261C),
                  Color(0x1012261C)
                ],
                stops: [0, 0.58, 1],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 550),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PERLENGKAPAN UNTUK PERJALANAN',
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(
                                color: Colors.white,
                                letterSpacing: 1.4,
                                fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    Text(
                      'Siapkan perjalananmu.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              height: 1.05),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Perlengkapan outdoor terpilih untuk perjalanan yang lebih nyaman dan terencana.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92)),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.tonal(
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: colors.primary),
                      onPressed: onCatalogTap,
                      child: const Text('Lihat perlengkapan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _CatalogToolbar extends StatelessWidget {
  const _CatalogToolbar({
    required this.itemCount,
    required this.totalCount,
    required this.controller,
    required this.query,
    required this.onQueryChanged,
    required this.onClearSearch,
  });

  final int itemCount;
  final int totalCount;
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final search = SizedBox(
          width: constraints.maxWidth >= 760 ? 360 : double.infinity,
          child: TextField(
            controller: controller,
            onChanged: onQueryChanged,
            decoration: InputDecoration(
              hintText: 'Cari perlengkapan',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: onClearSearch,
                      icon: const Icon(Icons.close)),
            ),
          ),
        );
        final heading =
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Cari perlengkapanmu',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text('$itemCount alat tampil · $totalCount dalam katalog',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]);
        if (constraints.maxWidth >= 760) {
          return Row(children: [Expanded(child: heading), search]);
        }
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 12), search]);
      });
}

class _SiteFooter extends StatelessWidget {
  const _SiteFooter();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: const Color(0xFF292622),
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Image.asset('assets/images/sabana-logo.png',
              width: 58, height: 58, fit: BoxFit.contain),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('SABANA OUTDOOR GROUP',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .5)),
                const SizedBox(height: 5),
                Text('Sewa perlengkapan untuk perjalanan alam terbuka.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.white70)),
              ])),
          if (MediaQuery.sizeOf(context).width > 700)
            Icon(Icons.landscape_outlined, color: colors.primary, size: 32),
        ]),
        const SizedBox(height: 24),
        const Divider(color: Colors.white24),
        const SizedBox(height: 10),
        Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text('© 2026 Sabana Outdoor Group · Bawang',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.white70)),
              Text('Katalog demonstrasi · Hubungi admin untuk ketersediaan',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.white70)),
            ]),
      ]),
    );
  }
}

class _HowToRent extends StatelessWidget {
  const _HowToRent({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cara Sewa Alat di SABANA Outdoor',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text('Tiga langkah sederhana untuk menyiapkan perlengkapan.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;
            final cardWidth =
                isWide ? (constraints.maxWidth - 24) / 3 : constraints.maxWidth;
            return Wrap(spacing: 12, runSpacing: 12, children: [
              SizedBox(
                width: cardWidth,
                child: const _HowToCard(
                  number: '01',
                  title: 'Pilih Alat',
                  description:
                      'Atur tanggal sewa dan pengembalian, lalu pilih perlengkapan outdoor yang kamu butuhkan dari katalog.',
                ),
              ),
              SizedBox(
                width: cardWidth,
                child: const _HowToCard(
                  number: '02',
                  title: 'Isi Data Diri',
                  description:
                      'Lengkapi nama, nomor WhatsApp aktif, dan siapkan foto kartu identitas (KTP/KTM/SIM) untuk diserahkan kepada admin.',
                ),
              ),
              SizedBox(
                width: cardWidth,
                child: const _HowToCard(
                  number: '03',
                  title: 'Konfirmasi & Pembayaran',
                  description:
                      'Cek kembali rincian pesanan dan koordinasikan pembayaran DP atau lunas dengan admin sebelum pengambilan barang.',
                ),
              ),
            ]);
          }),
          const SizedBox(height: 10),
          Text(
            'Pembayaran dan penerbitan kode booking dikonfirmasi oleh admin di luar aplikasi demo.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      );
}

class _HowToCard extends StatelessWidget {
  const _HowToCard(
      {required this.number, required this.title, required this.description});
  final String number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(number,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: colors.primary, fontWeight: FontWeight.w700)),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(description,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(height: 1.35)),
        ])),
      ]),
    );
  }
}
