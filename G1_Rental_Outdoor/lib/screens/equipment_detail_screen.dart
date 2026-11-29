import 'package:flutter/material.dart';

import '../models/equipment.dart';
import '../models/rental_booking.dart';
import 'booking_form_screen.dart';

class EquipmentDetailScreen extends StatelessWidget {
  const EquipmentDetailScreen({super.key, required this.equipment});
  final Equipment equipment;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Detail perlengkapan')),
        body: SafeArea(
            top: false,
            child: EquipmentDetailContent(
              equipment: equipment,
              returnBookingToCaller: true,
              onBooked: (_) {},
            )),
      );
}

/// Konten detail yang sama dipakai di layar ponsel dan panel layar lebar.
class EquipmentDetailContent extends StatelessWidget {
  const EquipmentDetailContent({
    super.key,
    required this.equipment,
    required this.onBooked,
    this.returnBookingToCaller = false,
  });

  final Equipment equipment;
  final ValueChanged<RentalBooking> onBooked;
  final bool returnBookingToCaller;

  Future<void> _startBooking(BuildContext context) async {
    final booking = await Navigator.of(context).push<RentalBooking>(
      MaterialPageRoute(
          builder: (_) => BookingFormScreen(equipment: equipment)),
    );
    if (!context.mounted || booking == null) return;
    if (returnBookingToCaller) {
      Navigator.of(context).pop(booking);
    } else {
      onBooked(booking);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final available = equipment.isAvailable;
    return Center(
        child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: ListView(padding: const EdgeInsets.all(24), children: [
        Container(
            height: 180,
            decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(28)),
            child: Icon(_categoryIcon(equipment.category),
                size: 92, color: colors.onPrimaryContainer)),
        const SizedBox(height: 24),
        Text(equipment.name, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          Chip(
              label: Text(equipment.category),
              avatar: const Icon(Icons.category_outlined)),
          Chip(
              label: Text(available ? 'Tersedia' : 'Sedang disewa'),
              avatar: Icon(
                  available ? Icons.check_circle_outline : Icons.event_busy)),
        ]),
        const SizedBox(height: 16),
        Card(
            child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Harga sewa',
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 4),
                      Text('Rp${equipment.dailyRate.toStringAsFixed(0)} / hari',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(color: colors.primary)),
                    ]))),
        const SizedBox(height: 16),
        Text('Tentang perlengkapan',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(equipment.description.isEmpty
            ? 'Tidak ada catatan tambahan.'
            : equipment.description),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: available ? () => _startBooking(context) : null,
          icon: const Icon(Icons.shopping_bag_outlined),
          label: Text(
              available ? 'Sewa perlengkapan ini' : 'Sedang tidak tersedia'),
        ),
        const SizedBox(height: 8),
        if (returnBookingToCaller)
          OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali ke daftar')),
      ]),
    ));
  }

  IconData _categoryIcon(String category) => switch (category) {
        'Camping' => Icons.cabin_outlined,
        'Tas Gunung' => Icons.backpack_outlined,
        'Peralatan Masak' => Icons.outdoor_grill_outlined,
        'Penerangan' => Icons.lightbulb_outline,
        _ => Icons.hiking,
      };
}
