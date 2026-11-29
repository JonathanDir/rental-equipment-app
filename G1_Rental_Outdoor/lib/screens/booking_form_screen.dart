import 'package:flutter/material.dart';

import '../models/equipment.dart';
import '../models/rental_booking.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key, required this.equipment});
  final Equipment equipment;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _daysController = TextEditingController(text: '1');

  @override
  void dispose() {
    _nameController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final days = int.parse(_daysController.text.trim());
    Navigator.of(context).pop(RentalBooking(
      equipmentId: widget.equipment.id,
      customerName: _nameController.text.trim(),
      days: days,
      totalPrice: widget.equipment.dailyRate * days,
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Form Penyewaan')),
        body: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) => Center(
                  child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Form(
                    key: _formKey,
                    child:
                        ListView(padding: const EdgeInsets.all(20), children: [
                      Text('Sewa ${widget.equipment.name}',
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text(
                          'Rp${widget.equipment.dailyRate.toStringAsFixed(0)} per hari'),
                      const SizedBox(height: 24),
                      TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                              labelText: 'Nama penyewa',
                              prefixIcon: Icon(Icons.person_outline),
                              border: OutlineInputBorder()),
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Nama penyewa wajib diisi'
                                  : null),
                      const SizedBox(height: 16),
                      TextFormField(
                          controller: _daysController,
                          decoration: const InputDecoration(
                              labelText: 'Lama sewa (hari)',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                              border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Lama sewa wajib diisi';
                            }
                            final days = int.tryParse(value.trim());
                            if (days == null || days < 1 || days > 30) {
                              return 'Masukkan jumlah hari 1 sampai 30';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) => _submit()),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.check),
                          label: const Text('Konfirmasi penyewaan')),
                    ])),
              )),
            )),
      );
}
