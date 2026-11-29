/// Data satu perlengkapan yang ditawarkan untuk disewa.
class Equipment {
  const Equipment({
    required this.id,
    required this.name,
    required this.category,
    required this.dailyRate,
    required this.isAvailable,
    this.description = '',
  });

  final String id;
  final String name;
  final String category;
  final double dailyRate;
  final bool isAvailable;
  final String description;

  Equipment copyWith({bool? isAvailable}) => Equipment(
        id: id,
        name: name,
        category: category,
        dailyRate: dailyRate,
        isAvailable: isAvailable ?? this.isAvailable,
        description: description,
      );
}
