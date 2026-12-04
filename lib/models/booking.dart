import 'package:southsea_cinema/models/booking_item.dart';

class Booking {
  const Booking({
    this.id,
    this.items = const [],
    required this.bookingNumber,
    required this.summary,
    required this.total,
    required this.date,
  });

  final int? id;
  final List<BookingItem> items;
  final int bookingNumber;
  final String summary;
  final double total;
  final String date;

  factory Booking.fromMap(Map<String, Object?> row,
          {List<BookingItem> items = const []}) =>
      Booking(
        items: List.unmodifiable(items),
        id: row['id'] as int?,
        bookingNumber: row['booking_number'] as int,
        summary: row['summary'] as String,
        total: (row['total'] as num).toDouble(),
        date: row['date'] as String,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'booking_number': bookingNumber,
        'summary': summary,
        'total': total,
        'date': date,
      };
}
