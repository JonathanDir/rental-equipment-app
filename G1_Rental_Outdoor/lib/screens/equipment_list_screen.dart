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
  String? _selectedId = 'EQ-001';
  String _query = '';
  String _category = 'Semua';

  List<String> get _categories => [
        'Semua',
        ..._repository.items.map((item) => item.category).toSet(),
      ];

  List<Equipment> get _visibleItems => _repository.items.where((item) {
        final matchesCategory =
            _category == 'Semua' || item.category == _category;
        final search = _query.trim().toLowerCase();
        final matchesQuery = search.isEmpty ||
            item.name.toLowerCase().contains(search) ||
            item.category.toLowerCase().contains(search) ||
            item.description.toLowerCase().contains(search);
        return matchesCategory && matchesQuery;
      }).toList();

  Equipment? get _selectedEquipment {
    for (final item in _visibleItems) {
      if (item.id == _selectedId) return item;
    }
    return null;
  }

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
    _completeBooking(booking);
  }

  Future<void> _addEquipment() async {
    final item = await Navigator.of(context).push<Equipment>(
      MaterialPageRoute(builder: (_) => const AddEquipmentScreen()),
    );
    if (!mounted || item == null) return;
    setState(() {
      _repository.add(item);
      _selectedId = item.id;
      _category = 'Semua';
      _query = '';
      _searchController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.name} ditambahkan ke daftar.')),
    );
  }

  void _completeBooking(RentalBooking booking) {
    _repository.markUnavailable(booking.equipmentId);
    setState(() => _selectedId = booking.equipmentId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Penyewaan dicatat · ${booking.customerName} · ${booking.days} hari · ${formatRupiah(booking.totalPrice)}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 20,
        title: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.terrain, color: Colors.white, size: 23),
          ),
          const SizedBox(width: 12),
          Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Rimba Rental',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text('PERLENGKAPAN OUTDOOR',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(letterSpacing: 1.1)),
              ]),
        ]),
        actions: [
          if (MediaQuery.sizeOf(context).width >= 600)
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
        child: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth >= 1024) return _buildWide();
          return _buildCompact(constraints.maxWidth >= 600);
        }),
      ),
    );
  }

  Widget _buildCompact(bool tablet) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: _buildListPane(tablet: tablet, widePane: false),
      ),
    );
  }

  Widget _buildWide() {
    final selected = _selectedEquipment;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1480),
        child: Row(children: [
          SizedBox(
              width: 440, child: _buildListPane(tablet: false, widePane: true)),
          const VerticalDivider(width: 1),
          Expanded(
            child: selected == null
                ? const _DetailPlaceholder()
                : EquipmentDetailContent(
                    key: ValueKey(selected.id),
                    equipment: selected,
                    onBooked: _completeBooking,
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _buildListPane({required bool tablet, required bool widePane}) {
    final items = _visibleItems;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding:
            EdgeInsets.fromLTRB(widePane ? 22 : 24, 24, widePane ? 22 : 24, 0),
        child: const _PageIntro(),
      ),
      Padding(
        padding:
            EdgeInsets.fromLTRB(widePane ? 22 : 24, 18, widePane ? 22 : 24, 0),
        child: TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: 'Cari perlengkapan',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none),
          ),
        ),
      ),
      SizedBox(
        height: 56,
        child: ListView.separated(
          padding: EdgeInsets.fromLTRB(
              widePane ? 22 : 24, 12, widePane ? 22 : 24, 4),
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
        padding:
            EdgeInsets.fromLTRB(widePane ? 22 : 24, 8, widePane ? 22 : 24, 8),
        child: Row(children: [
          Expanded(
            child: Text(
              _query.isEmpty && _category == 'Semua'
                  ? 'Semua perlengkapan'
                  : 'Hasil pencarian',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Text('${items.length} item',
              style: Theme.of(context).textTheme.labelLarge),
        ]),
      ),
      Expanded(
        child: items.isEmpty
            ? const _EmptyResults()
            : tablet
                ? GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 20),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 240,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 4,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) => EquipmentCard(
                      equipment: items[index],
                      onTap: () => _openDetail(items[index]),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                        widePane ? 18 : 20, 2, widePane ? 18 : 20, 20),
                    itemCount: items.length,
                    itemBuilder: (context, index) => EquipmentCard(
                      equipment: items[index],
                      selected: widePane && items[index].id == _selectedId,
                      onTap: () {
                        if (widePane) {
                          setState(() => _selectedId = items[index].id);
                        } else {
                          _openDetail(items[index]);
                        }
                      },
                    ),
                  ),
      ),
    ]);
  }
}

class _PageIntro extends StatelessWidget {
  const _PageIntro();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        'PERLENGKAPAN PILIHAN',
        style: theme.textTheme.labelMedium?.copyWith(
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.primary,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        'Siapkan perjalananmu.',
        style: theme.textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      Text(
        'Pilih alat yang dibutuhkan. Harga sewa dihitung per hari.',
        style: theme.textTheme.bodyMedium
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    ]);
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.search_off,
                size: 34,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 10),
            Text('Perlengkapan tidak ditemukan',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            const Text('Coba kata kunci atau kategori lain.'),
          ]),
        ),
      );
}

class _DetailPlaceholder extends StatelessWidget {
  const _DetailPlaceholder();

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.backpack_outlined,
              size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text('Pilih alat untuk melihat detail',
              style: Theme.of(context).textTheme.titleMedium),
        ]),
      );
}
