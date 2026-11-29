import 'package:flutter/material.dart';

import '../data/equipment_repository.dart';
import '../models/equipment.dart';
import '../models/rental_booking.dart';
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
  String? _selectedId = 'EQ-001';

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
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.name} ditambahkan ke daftar.')),
    );
  }

  void _completeBooking(RentalBooking booking) {
    _repository.markUnavailable(booking.equipmentId);
    setState(() => _selectedId = booking.equipmentId);
    final total = booking.totalPrice.toStringAsFixed(0);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          'Penyewaan ${booking.equipmentId} dicatat untuk ${booking.customerName} (${booking.days} hari, Rp$total).'),
    ));
  }

  Equipment? get _selectedEquipment =>
      _selectedId == null ? null : _repository.findById(_selectedId!);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Rental Outdoor'), actions: [
          IconButton(
              tooltip: 'Tambah perlengkapan',
              onPressed: _addEquipment,
              icon: const Icon(Icons.add_circle_outline)),
          const SizedBox(width: 8),
        ]),
        body: SafeArea(
            top: false,
            child: LayoutBuilder(builder: (context, constraints) {
              if (constraints.maxWidth >= 1024) return _buildWide();
              return _buildCompact(constraints.maxWidth);
            })),
      );

  Widget _buildCompact(double width) {
    final items = _repository.items;
    final tablet = width >= 600;
    return Center(
        child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1000),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: _SummaryHeader(
                itemCount: items.length,
                availableCount: _repository.availableCount)),
        Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Belum ada perlengkapan.'))
                : tablet
                    ? GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisExtent: 240,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 4),
                        itemCount: items.length,
                        itemBuilder: (context, index) => EquipmentCard(
                            equipment: items[index],
                            onTap: () => _openDetail(items[index])))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                        itemCount: items.length,
                        itemBuilder: (context, index) => EquipmentCard(
                            equipment: items[index],
                            onTap: () => _openDetail(items[index])))),
      ]),
    ));
  }

  Widget _buildWide() {
    final items = _repository.items;
    final selected = _selectedEquipment;
    return Center(
        child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1440),
      child: Row(children: [
        SizedBox(
            width: 410,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
                  child: _SummaryHeader(
                      itemCount: items.length,
                      availableCount: _repository.availableCount)),
              Expanded(
                  child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return EquipmentCard(
                            equipment: item,
                            selected: item.id == _selectedId,
                            onTap: () => setState(() => _selectedId = item.id));
                      })),
            ])),
        const VerticalDivider(width: 1),
        Expanded(
            child: selected == null
                ? const Center(
                    child: Text('Pilih perlengkapan untuk melihat detail.'))
                : EquipmentDetailContent(
                    key: ValueKey(selected.id),
                    equipment: selected,
                    onBooked: _completeBooking)),
      ]),
    ));
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.itemCount, required this.availableCount});
  final int itemCount;
  final int availableCount;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Perlengkapan untuk perjalananmu',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('$itemCount item · $availableCount tersedia'),
      ]);
}
