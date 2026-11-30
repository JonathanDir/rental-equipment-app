class RentalBooking {
  const RentalBooking({
    required this.equipmentId,
    required this.customerName,
    required this.nights,
    required this.totalPrice,
    required this.startDate,
    required this.endDate,
    required this.address,
    required this.whatsapp,
  });

  final String equipmentId;
  final String customerName;
  final int nights;
  final double totalPrice;
  final DateTime startDate;
  final DateTime endDate;
  final String address;
  final String whatsapp;
}
