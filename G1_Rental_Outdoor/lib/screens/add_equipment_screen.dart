import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/equipment.dart';

const _categories = [
  'Tenda',
  'Tas Gunung',
  'Sleeping Bag',
  'Kompor',
  'Matras',
  'Penerangan',
  'Peralatan Masak',
  'Lainnya'
];

class AddEquipmentScreen extends StatefulWidget {
  const AddEquipmentScreen({super.key});
  @override
  State<AddEquipmentScreen> createState() => _AddEquipmentScreenState();
}

class _AddEquipmentScreenState extends State<AddEquipmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _category = _categories.first;
  Uint8List? _imageBytes;
  String? _imageName;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(Equipment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      category: _category,
      nightlyRate: double.parse(_priceController.text.trim()),
      isAvailable: true,
      description: _descriptionController.text.trim(),
      imageBytes: _imageBytes,
    ));
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1400,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _imageBytes = null;
      _imageName = picked.name;
    });
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() => _imageBytes = bytes);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tambah perlengkapan')),
        body: SafeArea(
            top: false,
            child: Center(
                child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Form(
                  key: _formKey,
                  child: ListView(padding: const EdgeInsets.all(20), children: [
                    Text('Tambahkan ke katalog',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    const Text(
                        'Masukkan informasi dasar perlengkapan. Item yang disimpan langsung tersedia di daftar.'),
                    const SizedBox(height: 24),
                    Text('Foto produk',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    Container(
                      height: 190,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color:
                            Theme.of(context).colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color:
                                Theme.of(context).colorScheme.outlineVariant),
                      ),
                      child: _imageBytes == null
                          ? const Center(
                              child: Icon(Icons.photo_outlined, size: 48))
                          : Image.memory(_imageBytes!,
                              fit: BoxFit.contain, width: double.infinity),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.upload_outlined),
                      label: Text(_imageBytes == null
                          ? 'Pilih gambar produk'
                          : 'Ganti gambar produk'),
                    ),
                    if (_imageName != null) ...[
                      const SizedBox(height: 4),
                      Text(_imageName!,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: 20),
                    TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                            labelText: 'Nama perlengkapan',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                            border: OutlineInputBorder()),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Nama perlengkapan wajib diisi'
                                : null),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: const InputDecoration(
                            labelText: 'Kategori',
                            prefixIcon: Icon(Icons.category_outlined),
                            border: OutlineInputBorder()),
                        items: _categories
                            .map((value) => DropdownMenuItem(
                                value: value, child: Text(value)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _category = value);
                          }
                        }),
                    const SizedBox(height: 16),
                    TextFormField(
                        controller: _priceController,
                        decoration: const InputDecoration(
                            labelText: 'Harga sewa per malam',
                            prefixText: 'Rp ',
                            prefixIcon: Icon(Icons.payments_outlined),
                            border: OutlineInputBorder()),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Harga sewa wajib diisi';
                          }
                          final price = double.tryParse(value.trim());
                          if (price == null || !price.isFinite || price <= 0) {
                            return 'Masukkan angka lebih dari 0';
                          }
                          return null;
                        }),
                    const SizedBox(height: 16),
                    TextFormField(
                        controller: _descriptionController,
                        minLines: 2,
                        maxLines: 4,
                        decoration: const InputDecoration(
                            labelText: 'Deskripsi (opsional)',
                            alignLabelWithHint: true,
                            prefixIcon: Icon(Icons.notes_outlined),
                            border: OutlineInputBorder()),
                        textCapitalization: TextCapitalization.sentences),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Simpan perlengkapan')),
                  ])),
            ))),
      );
}
