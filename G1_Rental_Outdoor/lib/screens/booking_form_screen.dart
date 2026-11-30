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
  final _addressController = TextEditingController();
  final _whatsappController = TextEditingController();
  late DateTime _startDate;
  late DateTime _endDate;

  int get _nights => _endDate.difference(_startDate).inDays;

  @override
  void initState() {
    super.initState();
    final tomorrow =
        DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
    _startDate = tomorrow;
    _endDate = tomorrow.add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate({required bool isStart}) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: isStart ? today : _startDate.add(const Duration(days: 1)),
      lastDate: today.add(const Duration(days: 365)),
      helpText: isStart ? 'Pilih tanggal pinjam' : 'Pilih tanggal kembali',
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (!_endDate.isAfter(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      } else {
        _endDate = picked;
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(RentalBooking(
      equipmentId: widget.equipment.id,
      customerName: _nameController.text.trim(),
      nights: _nights,
      totalPrice: widget.equipment.nightlyRate * _nights,
      startDate: _startDate,
      endDate: _endDate,
      address: _addressController.text.trim(),
      whatsapp: _whatsappController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Form penyewaan')),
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
                    Text('Lengkapi data penyewa',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                        'Pastikan jadwal dan kontak yang dimasukkan sudah benar.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant)),
                    const SizedBox(height: 22),
                    _BookingItemSummary(equipment: widget.equipment),
                    const SizedBox(height: 24),
                    Text('Jadwal sewa',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                          child: _DateField(
                              label: 'Tanggal pinjam',
                              date: _startDate,
                              onTap: () => _chooseDate(isStart: true))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _DateField(
                              label: 'Tanggal kembali',
                              date: _endDate,
                              onTap: () => _chooseDate(isStart: false))),
                    ]),
                    const SizedBox(height: 8),
                    Text('Lama sewa: $_nights malam',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant)),
                    const SizedBox(height: 22),
                    Text('Data penyewa',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                          labelText: 'Nama lengkap',
                          prefixIcon: Icon(Icons.person_outline)),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Nama wajib diisi'
                              : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _whatsappController,
                      decoration: const InputDecoration(
                          labelText: 'Nomor WhatsApp',
                          hintText: '08xxxxxxxxxx',
                          prefixIcon: Icon(Icons.chat_outlined)),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final digits =
                            (value ?? '').replaceAll(RegExp(r'\D'), '');
                        if (digits.isEmpty) return 'Nomor WhatsApp wajib diisi';
                        if (digits.length < 9 || digits.length > 15) {
                          return 'Periksa kembali nomor WhatsApp';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                          labelText: 'Alamat',
                          hintText: 'Alamat tempat tinggal atau pengambilan',
                          prefixIcon: Icon(Icons.location_on_outlined),
                          alignLabelWithHint: true),
                      minLines: 2,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Alamat wajib diisi'
                              : null,
                    ),
                    const SizedBox(height: 20),
                    _PriceSummary(equipment: widget.equipment, nights: _nights),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.check),
                        label: const Text('Konfirmasi penyewaan')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _DateField extends StatelessWidget {
  const _DateField(
      {required this.label, required this.date, required this.onTap});
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.all(14), alignment: Alignment.centerLeft),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 5),
          Row(children: [
            const Icon(Icons.calendar_month_outlined, size: 18),
            const SizedBox(width: 7),
            Flexible(
                child: Text(_formatDate(date),
                    maxLines: 1, overflow: TextOverflow.ellipsis)),
          ]),
        ]),
      );
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

class _BookingItemSummary extends StatelessWidget {
  const _BookingItemSummary({required this.equipment});
  final Equipment equipment;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant)),
        child: Row(children: [
          Icon(Icons.inventory_2_outlined,
              color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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

class _PriceSummary extends StatelessWidget {
  const _PriceSummary({required this.equipment, required this.nights});
  final Equipment equipment;
  final int nights;

  @override
  Widget build(BuildContext context) {
    final total = equipment.nightlyRate * nights;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .primaryContainer
              .withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Perkiraan total · $nights malam',
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(formatRupiah(total),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary)),
        ])),
        const Icon(Icons.receipt_long_outlined),
      ]),
    );
  }
}
