import '../models/equipment.dart';

/// Menyimpan contoh produk dan perubahan katalog selama aplikasi berjalan.
class EquipmentRepository {
  EquipmentRepository() : _items = _createDemoCatalog();

  final List<Equipment> _items;

  static List<Equipment> _createDemoCatalog() {
    const categories = <String,
        ({
      String image,
      double baseRate,
      String description,
      List<String> names
    })>{
      'Tenda': (
        image: 'assets/images/tent-sabana.jpg',
        baseRate: 45000,
        description:
            'Tenda praktis untuk camping dan perjalanan singkat. Periksa kelengkapan sebelum berangkat.',
        names: [
          'Eiger Bayan 2P Tent',
          'Eiger Pangolin 4P',
          'Eiger Shipton 3P',
          'Eiger X-Hornbill 2P',
          'Eiger X-Santalum 4P',
          'Eiger Flash 2P'
        ],
      ),
      'Tas Gunung': (
        image: 'assets/images/carrier-sabana.jpg',
        baseRate: 35000,
        description:
            'Tas gunung dengan ruang penyimpanan dan kompartemen untuk perlengkapan trekking.',
        names: [
          'Eiger Amber 54',
          'Eiger Stout 55',
          'Eiger Jade 43',
          'Eiger Zulu 45',
          'Eiger Maven 48',
          'Eiger Paragon 50'
        ],
      ),
      'Sleeping Bag': (
        image: 'assets/images/sleeping-bag-sabana.jpg',
        baseRate: 18000,
        description:
            'Kantong tidur untuk beristirahat saat camping. Kenyamanan suhu bergantung kondisi dan lapisan pakaian.',
        names: [
          'Eiger Helarctos 250',
          'Eiger Lake Side',
          'Eiger Sleep Sack 600',
          'Eiger Sleep Sack 1000',
          'Eiger SB Tree Back Camo',
          'Eiger Comfort Blend Liner'
        ],
      ),
      'Kompor': (
        image: 'assets/images/stove-sabana.jpg',
        baseRate: 16000,
        description:
            'Kompor ringkas untuk kebutuhan memasak di area camping. Bahan bakar dijual terpisah.',
        names: [
          'Eiger Campfire Stove',
          'Eiger Strato Compact Stove',
          'Eiger Inferno Stove',
          'Eiger Folding Double Burner',
          'Eiger Portable Stove',
          'Eiger Camping Burner'
        ],
      ),
      'Matras': (
        image: 'assets/images/mat-sabana.jpg',
        baseRate: 12000,
        description:
            'Alas tidur ringan yang membantu memberi jarak antara badan dan permukaan tanah.',
        names: [
          'Arei Matras Corak V3',
          'Eiger Foldable Camping Mat',
          'Consina Matras Camping',
          'Arei Matras Compact',
          'Eiger Trek Mat',
          'Consina Alu Mat'
        ],
      ),
      'Penerangan': (
        image: 'assets/images/headlamp-sabana.jpg',
        baseRate: 10000,
        description:
            'Lampu untuk membantu penerangan di sekitar tenda dan jalur saat kondisi minim cahaya.',
        names: [
          'Eiger Axial Pro Headlamp',
          'Eiger Monocle 350 Headlamp',
          'Eiger Akula 180 Headlamp',
          'Eiger WS Glint 300',
          'Eiger Adjustable Headlamp',
          'Eiger Waigeo Camping Lantern'
        ],
      ),
    };

    final items = <Equipment>[];
    var index = 1;
    for (final entry in categories.entries) {
      for (var i = 0; i < entry.value.names.length; i++) {
        items.add(Equipment(
          id: 'EQ-${index.toString().padLeft(3, '0')}',
          name: entry.value.names[i],
          category: entry.key,
          nightlyRate: entry.value.baseRate + (i * 5000),
          isAvailable: true,
          description: entry.value.description,
          imageAsset: entry.value.image,
        ));
        index++;
      }
    }
    return items;
  }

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
