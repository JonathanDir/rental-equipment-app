import '../models/equipment.dart';

/// Memegang data dan perubahan perlengkapan selama aplikasi berjalan.
class EquipmentRepository {
  final List<Equipment> _items = [
    const Equipment(
      id: 'EQ-001',
      name: 'Tenda Dome 3 Orang',
      category: 'Tenda',
      nightlyRate: 45000,
      isAvailable: true,
      description: 'Tenda dome ringkas untuk perjalanan singkat dan camping akhir pekan.',
      imageAsset: 'assets/images/tent.jpg',
    ),
    const Equipment(
      id: 'EQ-002',
      name: 'Carrier Trekking 60L',
      category: 'Tas',
      nightlyRate: 45000,
      isAvailable: true,
      description: 'Carrier berkapasitas besar dengan bantalan punggung untuk perjalanan beberapa hari.',
      imageAsset: 'assets/images/carrier.jpg',
    ),
    const Equipment(
      id: 'EQ-003',
      name: 'Kompor Camping Portable',
      category: 'Kompor',
      nightlyRate: 15000,
      isAvailable: true,
      description: 'Kompor satu tungku yang mudah dibawa untuk memasak di area camping.',
      imageAsset: 'assets/images/stove.jpg',
    ),
    const Equipment(
      id: 'EQ-004',
      name: 'Sleeping Bag 10°C',
      category: 'Sleeping Bag',
      nightlyRate: 15000,
      isAvailable: true,
      description: 'Kantong tidur ringan untuk menjaga badan tetap hangat saat malam.',
      imageAsset: 'assets/images/sleeping-bag.jpg',
    ),
    const Equipment(
      id: 'EQ-005',
      name: 'Matras Camping',
      category: 'Matras',
      nightlyRate: 10000,
      isAvailable: true,
      description: 'Alas tidur ringan dengan permukaan berlapis untuk camping.',
      imageAsset: 'assets/images/mat.jpg',
    ),
    const Equipment(
      id: 'EQ-006',
      name: 'Headlamp Rechargeable',
      category: 'Penerangan',
      nightlyRate: 15000,
      isAvailable: true,
      description: 'Lampu kepala untuk membantu aktivitas saat kondisi gelap.',
      imageAsset: 'assets/images/headlamp.jpg',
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
