import 'package:flutter/material.dart';

import '../models/equipment.dart';
import '../models/rental_booking.dart';
import '../utils/formatters.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key, required this.equipment});
  final Equipment equipment;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nightsController = TextEditingController(text: '1');

  int? get _nights => int.tryParse(_nightsController.text.trim());

  @override
  void dispose() {
    _nameController.dispose();
    _nightsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final nights = _nights!;
    Navigator.of(context).pop(RentalBooking(
      equipmentId: widget.equipment.id,
      customerName: _nameController.text.trim(),
      nights: nights,
      totalPrice: widget.equipment.nightlyRate * nights,
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Penyewaan')),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
                  children: [
                    Text('Data penyewaan',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text('Isi informasi penyewa untuk melanjutkan.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant)),
                    const SizedBox(height: 22),
                    _BookingItemSummary(equipment: widget.equipment),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama penyewa',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Nama penyewa wajib diisi'
                              : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nightsController,
                      decoration: const InputDecoration(
                        labelText: 'Lama sewa',
                        hintText: 'Maksimal 30 malam',
                        suffixText: 'malam',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Lama sewa wajib diisi';
                        }
                        final nights = int.tryParse(value.trim());
                        if (nights == null || nights < 1 || nights > 30) {
                          return 'Masukkan jumlah malam dari 1 sampai 30';
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 20),
                    _PriceSummary(equipment: widget.equipment, nights: _nights),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.check),
                      label: const Text('Konfirmasi penyewaan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _BookingItemSummary extends StatelessWidget {
  const _BookingItemSummary({required this.equipment});
  final Equipment equipment;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(13)),
          child: Icon(
            _categoryIcon(equipment.category),
            color: colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(equipment.name,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text(
              '${equipment.category} · ${formatRupiah(equipment.nightlyRate)} / malam'),
        ])),
      ]),
    );
  }

  IconData _categoryIcon(String category) => switch (category) {
        'Tenda' => Icons.cabin_outlined,
        'Tas' => Icons.backpack_outlined,
        'Kompor' || 'Peralatan Masak' => Icons.outdoor_grill_outlined,
        'Sleeping Bag' => Icons.bed_outlined,
        'Matras' => Icons.crop_square,
        'Penerangan' => Icons.lightbulb_outline,
        _ => Icons.hiking,
      };
}

class _PriceSummary extends StatelessWidget {
  const _PriceSummary({required this.equipment, required this.nights});
  final Equipment equipment;
  final int? nights;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = nights == null || nights! < 1 || nights! > 30
        ? null
        : equipment.nightlyRate * nights!;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EEE8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Perkiraan total',
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: colors.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text(
            total == null ? 'Isi lama sewa yang valid' : formatRupiah(total),
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700, color: colors.primary),
          ),
        ])),
        const Icon(Icons.receipt_long_outlined),
      ]),
    );
  }
}
