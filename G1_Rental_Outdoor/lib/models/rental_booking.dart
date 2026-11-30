class RentalBooking {
  const RentalBooking({
    required this.equipmentId,
    required this.customerName,
    required this.nights,
    required this.totalPrice,
  });

  final String equipmentId;
  final String customerName;
  final int nights;
  final double totalPrice;
}
