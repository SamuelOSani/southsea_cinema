import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking.dart';

void main() {
  test('A new booking omits its generated ID', () {
    const booking = Booking(
        bookingNumber: 1001,
        summary: '2 x Weapons',
        total: 13,
        date: '03/12/2026 19:00');
    expect(booking.toMap(), {
      'booking_number': 1001,
      'summary': '2 x Weapons',
      'total': 13.0,
      'date': '03/12/2026 19:00',
    });
    expect(Booking.fromMap(booking.toMap()).id, isNull);
  });

  test('A saved booking round-trips and accepts an integer database total', () {
    final row = <String, Object?>{
      'id': 2,
      'booking_number': 1002,
      'summary': '2 x Digger',
      'total': 13,
      'date': '03/12/2026 20:00',
    };
    final booking = Booking.fromMap(row);
    expect(booking.total, isA<double>());
    expect(booking.toMap(), row);
    expect(booking.id, 2);
  });
}
