import 'package:flutter/material.dart';

import '../models/equipment.dart';

/// Kartu alat yang digunakan ulang pada tampilan daftar, grid, dan panel lebar.
class EquipmentCard extends StatelessWidget {
  const EquipmentCard(
      {super.key,
      required this.equipment,
      required this.onTap,
      this.selected = false});

  final Equipment equipment;
  final VoidCallback onTap;
  final bool selected;

  String _formatPrice(double value) {
    final digits = value.toStringAsFixed(0);
    final result = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) result.write('.');
      result.write(digits[i]);
    }
    return 'Rp$result / hari';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final available = equipment.isAvailable;
    return Card(
      clipBehavior: Clip.antiAlias,
      color: selected ? colors.secondaryContainer : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: Icon(_iconFor(equipment.category)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(equipment.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 5),
                    Text(equipment.category,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(_formatPrice(equipment.dailyRate),
                              style: Theme.of(context).textTheme.labelLarge),
                          Chip(
                              visualDensity: VisualDensity.compact,
                              avatar: Icon(
                                  available
                                      ? Icons.check_circle
                                      : Icons.event_busy,
                                  size: 16),
                              label: Text(available ? 'Tersedia' : 'Disewa')),
                        ]),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String category) => switch (category) {
        'Camping' => Icons.cabin_outlined,
        'Tas Gunung' => Icons.backpack_outlined,
        'Peralatan Masak' => Icons.outdoor_grill_outlined,
        'Penerangan' => Icons.lightbulb_outline,
        _ => Icons.hiking,
      };
}
