class RentalBooking {
  const RentalBooking({
    required this.equipmentId,
    required this.customerName,
    required this.days,
    required this.totalPrice,
  });

  final String equipmentId;
  final String customerName;
  final int days;
  final double totalPrice;
}
