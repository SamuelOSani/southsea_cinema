import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  late CinemaDatabase cinema;

  setUp(() {
    cinema = CinemaDatabase(
        factory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
        seed: false);
  });
  tearDown(() => cinema.close());

  test('An empty database starts numbering at 1001', () async {
    expect(await cinema.getAllBookings(), isEmpty);
    expect(await cinema.getNextBookingNumber(), 1001);
  });

  test('Records preserve fields and are ordered by descending booking number',
      () async {
    final id = await cinema.insertBooking(const Booking(
        bookingNumber: 1004,
        summary: 'Two tickets',
        total: 13,
        date: '03/12/2026 19:00'));
    await cinema.insertBooking(const Booking(
        bookingNumber: 1002,
        summary: 'One ticket',
        total: 6.50,
        date: '01/12/2026 19:00'));
    final bookings = await cinema.getAllBookings();
    expect(bookings.map((b) => b.bookingNumber), [1004, 1002]);
    expect(bookings.first.toMap(), {
      'id': id,
      'booking_number': 1004,
      'summary': 'Two tickets',
      'total': 13.0,
      'date': '03/12/2026 19:00',
    });
    expect(await cinema.getNextBookingNumber(), 1005);
  });

  test('Concurrent checkouts receive distinct consecutive numbers', () async {
    await Future.wait(List.generate(
        2,
        (_) => cinema.saveBooking(
            summary: 'One ticket', total: 6.50, date: 'Today')));
    expect((await cinema.getAllBookings()).map((b) => b.bookingNumber),
        [1002, 1001]);
    await cinema.close();
    expect(await cinema.getAllBookings(), isEmpty);
  });

  test('A newly created database seeds two sample bookings', () async {
    final seeded = CinemaDatabase(
        factory: databaseFactoryFfi, databasePath: inMemoryDatabasePath);
    addTearDown(seeded.close);
    expect((await seeded.getAllBookings()).map((b) => b.bookingNumber),
        [1002, 1001]);
    expect(await seeded.getNextBookingNumber(), 1003);
  });
}
