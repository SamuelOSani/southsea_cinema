import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  const weapons =
      BookingItem(filmTitle: 'Weapons', quantity: 2, unitPrice: 6.50);
  const digger = BookingItem(filmTitle: 'Digger', quantity: 1, unitPrice: 6.50);

  test('A file-backed version 1 booking survives upgrade and reopen', () async {
    final directory =
        await Directory.systemTemp.createTemp('cinema_migration_');
    addTearDown(() => directory.delete(recursive: true));
    final file = '${directory.path}/cinema.db';
    final legacy = await databaseFactoryFfi.openDatabase(
      file,
      options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute('''
          CREATE TABLE bookings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            booking_number INTEGER NOT NULL UNIQUE,
            summary TEXT NOT NULL,
            total REAL NOT NULL,
            date TEXT NOT NULL
          )
        ''');
          }),
    );
    final row = <String, Object?>{
      'id': 4,
      'booking_number': 1003,
      'summary': 'Old films',
      'total': 19.5,
      'date': '01/12/2026 20:00',
    };
    try {
      await legacy.insert('bookings', row);
    } finally {
      await legacy.close();
    }

    final cinema =
        CinemaDatabase(factory: databaseFactoryFfi, databasePath: file);
    addTearDown(cinema.close);
    expect(await (await cinema.database).getVersion(), 2);
    final old = (await cinema.getAllBookings()).single;
    expect(old.toMap(), row);
    expect(old.items, isEmpty);
    final saved = await cinema.saveBooking(
      summary: 'New films',
      total: 19.50,
      date: 'Today',
      items: [weapons, digger],
    );
    expect(saved.bookingNumber, 1004);

    await cinema.close();
    final history = await cinema.getAllBookings();
    expect(history.map((booking) => booking.bookingNumber), [1004, 1003]);
    expect(history.first.items.map((item) => item.filmTitle),
        ['Weapons', 'Digger']);
    expect(history.first.items.first.lineTotal, 13);
    expect(history.last.toMap(), row);
  });

  test('Checkout writes parent and linked items or rolls back all rows',
      () async {
    final cinema = CinemaDatabase(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
      seed: false,
    );
    addTearDown(cinema.close);
    const invalid =
        BookingItem(filmTitle: 'Digger', quantity: 0, unitPrice: 6.50);
    await expectLater(
        cinema.saveBooking(
          summary: 'Invalid',
          total: 13,
          date: 'Today',
          items: [weapons, invalid],
        ),
        throwsA(isA<DatabaseException>()));
    final db = await cinema.database;
    expect(await db.query('bookings'), isEmpty);
    expect(await db.query('booking_items'), isEmpty);

    final booking = await cinema.saveBooking(
      summary: 'Both films',
      total: 19.50,
      date: 'Today',
      items: [weapons, digger],
    );
    final rows = await db.query('booking_items', orderBy: 'id');
    expect(booking.bookingNumber, 1001);
    expect(await db.query('bookings'), [booking.toMap()]);
    expect(rows.map((row) => row['booking_id']), [booking.id, booking.id]);
    expect(rows.map((row) => row['quantity']), [2, 1]);
    expect(rows.map((row) => row['unit_price']), [6.50, 6.50]);
  });
}
