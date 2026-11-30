import 'package:flutter/material.dart';

import '../models/equipment.dart';
import '../models/rental_booking.dart';
import '../utils/formatters.dart';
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
          ),
        ),
      );
}

/// Konten layar detail perlengkapan.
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
        constraints: const BoxConstraints(maxWidth: 780),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
          children: [
            _EquipmentArtwork(equipment: equipment),
            const SizedBox(height: 24),
            Text(
              equipment.name,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _InfoTag(
                  icon: Icons.category_outlined, label: equipment.category),
              _InfoTag(
                icon: available ? Icons.check_circle_outline : Icons.schedule,
                label: available ? 'Tersedia untuk disewa' : 'Sedang disewa',
                positive: available,
              ),
            ]),
            const SizedBox(height: 24),
            Card(
              color: colors.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Harga sewa',
                                style: Theme.of(context).textTheme.labelLarge),
                            const SizedBox(height: 4),
                            Text(
                              '${formatRupiah(equipment.nightlyRate)} / malam',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ]),
                    ),
                    Icon(Icons.payments_outlined,
                        color: colors.primary, size: 28),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Tentang perlengkapan',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              equipment.description.isEmpty
                  ? 'Belum ada deskripsi untuk alat ini.'
                  : equipment.description,
              style:
                  Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: available ? () => _startBooking(context) : null,
              icon: const Icon(Icons.event_available_outlined),
              label: Text(available
                  ? 'Sewa alat ini'
                  : 'Alat sedang tidak tersedia'),
            ),
            if (returnBookingToCaller) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali ke daftar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EquipmentArtwork extends StatelessWidget {
  const _EquipmentArtwork({required this.equipment});
  final Equipment equipment;

  @override
  Widget build(BuildContext context) {
    final (icon, tint) = switch (equipment.category) {
      'Camping' || 'Tenda' => (Icons.cabin_outlined, const Color(0xFFE5E9DC)),
      'Tas Gunung' || 'Tas' => (Icons.backpack_outlined, const Color(0xFFEDE4D8)),
      'Peralatan Masak' || 'Kompor' => (
          Icons.outdoor_grill_outlined,
          const Color(0xFFF4E6D9)
        ),
      'Sleeping Bag' => (Icons.bed_outlined, const Color(0xFFE5E9DC)),
      'Matras' => (Icons.crop_square, const Color(0xFFEDE4D8)),
      'Penerangan' => (Icons.lightbulb_outline, const Color(0xFFF3EBD0)),
      _ => (Icons.hiking, Theme.of(context).colorScheme.primaryContainer),
    };
    return Container(
      height: 280,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(18)),
      child: equipment.imageAsset == null
          ? Center(child: Icon(icon, size: 74, color: const Color(0xFF40533A)))
          : Image.asset(
              equipment.imageAsset!,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Center(
                child: Icon(icon, size: 74, color: const Color(0xFF40533A)),
              ),
            ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag(
      {required this.icon, required this.label, this.positive = false});
  final IconData icon;
  final String label;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon,
            size: 16,
            color:
                positive ? const Color(0xFF347451) : colors.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(label),
      ]),
    );
  }
}
