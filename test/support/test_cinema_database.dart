import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';

class TestCinemaDatabase extends CinemaDatabase {
  final List<Booking> bookings = [];
  bool failSave = false;
  bool failRead = false;

  @override
  Future<List<Booking>> getAllBookings() async {
    if (failRead) throw StateError('Read failed');
    return bookings.reversed.toList();
  }

  @override
  Future<Booking> saveBooking({
    required String summary,
    required double total,
    required String date,
    List<BookingItem> items = const [],
  }) async {
    if (failSave) throw StateError('Save failed');
    final booking = Booking(
        bookingNumber: 1001 + bookings.length,
        summary: summary,
        total: total,
        date: date,
        items: items);
    bookings.add(booking);
    return booking;
  }
}
