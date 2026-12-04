class BookingItem {
  const BookingItem({
    required this.filmTitle,
    required this.quantity,
    required this.unitPrice,
  });

  final String filmTitle;
  final int quantity;
  final double unitPrice;

  double get lineTotal => quantity * unitPrice;

  factory BookingItem.fromMap(Map<String, Object?> row) => BookingItem(
        filmTitle: row['film_title'] as String,
        quantity: row['quantity'] as int,
        unitPrice: (row['unit_price'] as num).toDouble(),
      );

  Map<String, Object?> toMap(int bookingId) => {
        'booking_id': bookingId,
        'film_title': filmTitle,
        'quantity': quantity,
        'unit_price': unitPrice,
      };
}
