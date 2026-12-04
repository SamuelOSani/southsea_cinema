import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking_item.dart';

void main() {
  test('Booking items store the parent ID and calculate a line total', () {
    const item =
        BookingItem(filmTitle: 'Weapons', quantity: 3, unitPrice: 6.50);
    final row = item.toMap(12);
    expect(row, {
      'booking_id': 12,
      'film_title': 'Weapons',
      'quantity': 3,
      'unit_price': 6.5
    });
    expect(BookingItem.fromMap(row).lineTotal, 19.50);
  });
}
