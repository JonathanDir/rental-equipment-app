import 'dart:typed_data';

/// Data satu perlengkapan yang ditawarkan untuk disewa.
class Equipment {
  const Equipment({
    required this.id,
    required this.name,
    required this.category,
    required this.nightlyRate,
    required this.isAvailable,
    this.description = '',
    this.imageAsset,
    this.imageBytes,
  });

  final String id;
  final String name;
  final String category;
  final double nightlyRate;
  final bool isAvailable;
  final String description;
  final String? imageAsset;
  final Uint8List? imageBytes;

  Equipment copyWith({bool? isAvailable}) => Equipment(
        id: id,
        name: name,
        category: category,
        nightlyRate: nightlyRate,
        isAvailable: isAvailable ?? this.isAvailable,
        description: description,
        imageAsset: imageAsset,
        imageBytes: imageBytes,
      );
}
