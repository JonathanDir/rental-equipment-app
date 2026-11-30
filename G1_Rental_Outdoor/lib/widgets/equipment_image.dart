import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Menampilkan foto yang diunggah atau foto bawaan katalog.
class EquipmentImage extends StatelessWidget {
  const EquipmentImage({
    super.key,
    this.bytes,
    this.asset,
    required this.fallback,
    this.fit = BoxFit.cover,
  });

  final Uint8List? bytes;
  final String? asset;
  final IconData fallback;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (bytes != null) {
      return Image.memory(bytes!,
          fit: fit, errorBuilder: (_, __, ___) => _empty(colors));
    }
    if (asset != null) {
      return Image.asset(asset!,
          fit: fit, errorBuilder: (_, __, ___) => _empty(colors));
    }
    return _empty(colors);
  }

  Widget _empty(ColorScheme colors) => Center(
        child: Icon(fallback, size: 48, color: colors.primary),
      );
}
