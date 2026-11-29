import '../models/equipment.dart';

/// Memegang data dan perubahan perlengkapan selama aplikasi berjalan.
class EquipmentRepository {
  final List<Equipment> _items = [
    const Equipment(
      id: 'EQ-001',
      name: 'Tenda Dome 4 Orang',
      category: 'Camping',
      dailyRate: 75000,
      isAvailable: true,
      description: 'Tenda keluarga yang nyaman untuk perjalanan akhir pekan.',
    ),
    const Equipment(
      id: 'EQ-002',
      name: 'Carrier 60L',
      category: 'Tas Gunung',
      dailyRate: 50000,
      isAvailable: true,
      description: 'Tas gunung berkapasitas besar dengan rangka penyangga.',
    ),
    const Equipment(
      id: 'EQ-003',
      name: 'Kompor Portable',
      category: 'Peralatan Masak',
      dailyRate: 30000,
      isAvailable: true,
      description: 'Kompor ringkas untuk memasak saat berkemah.',
    ),
  ];

  List<Equipment> get items => List.unmodifiable(_items);
  int get availableCount => _items.where((item) => item.isAvailable).length;

  void add(Equipment item) => _items.add(item);

  Equipment? findById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  void markUnavailable(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index >= 0) _items[index] = _items[index].copyWith(isAvailable: false);
  }
}
