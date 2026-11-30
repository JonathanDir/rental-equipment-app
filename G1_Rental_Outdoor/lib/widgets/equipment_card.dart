import 'package:flutter/material.dart';

import '../models/equipment.dart';
import '../utils/formatters.dart';

class EquipmentCard extends StatelessWidget {
  const EquipmentCard({
    super.key,
    required this.equipment,
    required this.onTap,
    this.selected = false,
  });

  final Equipment equipment;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final available = equipment.isAvailable;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      clipBehavior: Clip.antiAlias,
      elevation: selected ? 1 : 0,
      color: selected ? colors.secondaryContainer : colors.surfaceContainerLow,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _CategoryMark(category: equipment.category),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      equipment.category.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            letterSpacing: 0.8,
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      equipment.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${formatRupiah(equipment.dailyRate)} / hari',
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colors.primary,
                                  ),
                        ),
                        _AvailabilityLabel(available: available),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryMark extends StatelessWidget {
  const _CategoryMark({required this.category});
  final String category;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, background, foreground) = switch (category) {
      'Camping' => (
          Icons.cabin_outlined,
          const Color(0xFFE5E9DC),
          const Color(0xFF40533A)
        ),
      'Tas Gunung' => (
          Icons.backpack_outlined,
          const Color(0xFFEDE4D8),
          const Color(0xFF785B3B)
        ),
      'Peralatan Masak' => (
          Icons.outdoor_grill_outlined,
          const Color(0xFFF4E6D9),
          const Color(0xFF9A5B2E)
        ),
      'Penerangan' => (
          Icons.lightbulb_outline,
          const Color(0xFFF3EBD0),
          const Color(0xFF826A28)
        ),
      _ => (Icons.hiking, colors.primaryContainer, colors.onPrimaryContainer),
    };
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: foreground, size: 30),
    );
  }
}

class _AvailabilityLabel extends StatelessWidget {
  const _AvailabilityLabel({required this.available});
  final bool available;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(
        available ? Icons.check_circle : Icons.schedule,
        size: 14,
        color: available ? const Color(0xFF347451) : colors.onSurfaceVariant,
      ),
      const SizedBox(width: 4),
      Text(
        available ? 'Tersedia' : 'Disewa',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color:
                  available ? const Color(0xFF347451) : colors.onSurfaceVariant,
            ),
      ),
    ]);
  }
}
