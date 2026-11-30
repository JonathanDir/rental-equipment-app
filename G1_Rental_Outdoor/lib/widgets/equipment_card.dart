import 'package:flutter/material.dart';

import '../models/equipment.dart';
import '../utils/formatters.dart';
import 'equipment_image.dart';

class EquipmentCard extends StatelessWidget {
  const EquipmentCard(
      {super.key, required this.equipment, required this.onTap});

  final Equipment equipment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _ProductPhoto(equipment: equipment)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(
                        equipment.category.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              letterSpacing: 1,
                              fontWeight: FontWeight.w700,
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ),
                    _AvailabilityDot(available: equipment.isAvailable),
                  ]),
                  const SizedBox(height: 7),
                  Text(
                    equipment.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Sewa / malam',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: colors.onSurfaceVariant)),
                            const SizedBox(height: 2),
                            Text(
                              formatRupiah(equipment.nightlyRate),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_outward,
                          size: 19, color: colors.onSurfaceVariant),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductPhoto extends StatelessWidget {
  const _ProductPhoto({required this.equipment});
  final Equipment equipment;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF0F1EC),
      child: EquipmentImage(
        bytes: equipment.imageBytes,
        asset: equipment.imageAsset,
        fallback: _categoryIcon(equipment.category),
        fit: BoxFit.contain,
      ),
    );
  }

  IconData _categoryIcon(String category) => switch (category) {
        'Tenda' => Icons.cabin_outlined,
        'Tas Gunung' => Icons.backpack_outlined,
        'Kompor' => Icons.outdoor_grill_outlined,
        'Sleeping Bag' => Icons.bed_outlined,
        'Matras' => Icons.crop_square,
        'Penerangan' => Icons.lightbulb_outline,
        _ => Icons.hiking,
      };
}

class _AvailabilityDot extends StatelessWidget {
  const _AvailabilityDot({required this.available});
  final bool available;

  @override
  Widget build(BuildContext context) {
    final color = available ? const Color(0xFF33734F) : const Color(0xFF866B4B);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(available ? 'Tersedia' : 'Disewa',
          style:
              Theme.of(context).textTheme.labelSmall?.copyWith(color: color)),
    ]);
  }
}
