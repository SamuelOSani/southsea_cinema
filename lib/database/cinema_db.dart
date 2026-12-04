import 'package:path/path.dart' as path;
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';
import 'package:sqflite/sqflite.dart';

class CinemaDatabase {
  CinemaDatabase(
      {DatabaseFactory? factory, String? databasePath, this.seed = true})
      : _factory = factory,
        _path = databasePath;

  static final instance = CinemaDatabase();
  final DatabaseFactory? _factory;
  final String? _path;
  final bool seed;
  Future<Database>? _connection;

  Future<Database> get database => _connection ??= Future.microtask(_open);

  Future<Database> _open() async {
    try {
      final factory = _factory ?? databaseFactory;
      return await factory.openDatabase(
        _path ?? path.join(await factory.getDatabasesPath(), 'cinema.db'),
        options: OpenDatabaseOptions(
          version: 2,
          onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: _create,
          onUpgrade: (db, oldVersion, newVersion) async {
            if (oldVersion < 2) await _createItems(db);
          },
        ),
      );
    } catch (_) {
      _connection = null;
      rethrow;
    }
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_number INTEGER NOT NULL UNIQUE,
        summary TEXT NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
    await _createItems(db);
    if (!seed) return;
    for (final booking in [
      const Booking(
          bookingNumber: 1001,
          summary: 'Sample: 2 x Weapons (2025)',
          total: 13,
          date: '01/11/2026 18:00'),
      const Booking(
          bookingNumber: 1002,
          summary: 'Sample: 1 x Digger (2026)',
          total: 6.50,
          date: '02/11/2026 19:00'),
    ]) {
      await db.insert('bookings', booking.toMap());
    }
  }

  Future<void> _createItems(Database db) => db.execute('''
      CREATE TABLE IF NOT EXISTS booking_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      booking_id INTEGER NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
      film_title TEXT NOT NULL,
      quantity INTEGER NOT NULL CHECK (quantity > 0),
      unit_price REAL NOT NULL CHECK (unit_price >= 0)
    )
  ''');

  Future<int> insertBooking(Booking booking) async =>
      (await database).insert('bookings', booking.toMap());

  Future<List<Booking>> getAllBookings() async {
    return (await database).transaction((txn) async {
      final rows = await txn.query('bookings', orderBy: 'booking_number DESC');
      final itemsByBooking = <int, List<BookingItem>>{};
      for (final item in await txn.query('booking_items', orderBy: 'id')) {
        final bookingId = item['booking_id'] as int;
        (itemsByBooking[bookingId] ??= []).add(BookingItem.fromMap(item));
      }
      return rows
          .map((row) => Booking.fromMap(row,
              items: itemsByBooking[row['id']] ?? const []))
          .toList();
    });
  }

  Future<int> getNextBookingNumber() async => _nextNumber(await database);

  Future<int> _nextNumber(DatabaseExecutor db) async {
    final rows = await db
        .rawQuery('SELECT MAX(booking_number) AS maximum FROM bookings');
    return ((rows.single['maximum'] as int?) ?? 1000) + 1;
  }

  Future<Booking> saveBooking({
    required String summary,
    required double total,
    required String date,
    List<BookingItem> items = const [],
  }) async {
    return (await database).transaction((txn) async {
      final booking = Booking(
          bookingNumber: await _nextNumber(txn),
          summary: summary,
          total: total,
          date: date);
      final id = await txn.insert('bookings', booking.toMap());
      for (final item in items) {
        await txn.insert('booking_items', item.toMap(id));
      }
      return Booking.fromMap({...booking.toMap(), 'id': id}, items: items);
    });
  }

  Future<void> close() async {
    final connection = _connection;
    if (connection == null) return;
    await (await connection).close();
    _connection = null;
  }
}
