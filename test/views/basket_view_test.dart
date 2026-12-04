import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';

import 'package:southsea_cinema/models/booking.dart';

import '../support/test_cinema_database.dart';

void main() {
  late TestCinemaDatabase database;
  setUp(() => database = TestCinemaDatabase());
  final basket = BasketRepository.instance;

  const weapons = Movie(
    id: 'weapons-2025',
    title: 'Weapons (2025)',
    description: 'Horror film',
    ageRating: '18',
    showtime: '21:00',
    ticketPrice: 6.50,
    posterPath: 'assets/images/weapons.jpg',
  );

  const digger = Movie(
    id: 'digger-2026',
    title: 'Digger (2026)',
    description: 'Action film',
    ageRating: '15',
    showtime: '19:30',
    ticketPrice: 6.50,
    posterPath: 'assets/images/digger.jpg',
  );

  setUp(() {
    basket.clear();
  });

  tearDown(() {
    basket.clear();
  });

  testWidgets('Removing one movie keeps the other movie', (tester) async {
    basket.addTickets(weapons, 2);
    basket.addTickets(digger, 1);

    await tester.pumpWidget(
      MaterialApp(home: BasketView(database: database)),
    );

    expect(find.text('Weapons (2025)'), findsOneWidget);
    expect(find.text('Digger (2026)'), findsOneWidget);
    expect(basket.total, 19.50);

    await tester.tap(find.byTooltip('Remove Weapons (2025)'));
    await tester.pump();

    expect(find.text('Weapons (2025)'), findsNothing);
    expect(find.text('Digger (2026)'), findsOneWidget);
    expect(basket.items.length, 1);
    expect(basket.total, 6.50);
  });

  testWidgets('Clear Basket removes all tickets', (tester) async {
    basket.addTickets(weapons, 2);
    basket.addTickets(digger, 1);

    await tester.pumpWidget(
      MaterialApp(home: BasketView(database: database)),
    );

    await tester.tap(find.text('Clear Basket'));
    await tester.pump();

    expect(basket.items, isEmpty);
    expect(basket.total, 0.0);
    expect(find.text('Your basket is empty.'), findsOneWidget);
  });

  testWidgets('Checkout confirms the total and clears the basket',
      (tester) async {
    basket.addTickets(weapons, 2);
    basket.addTickets(digger, 1);

    await tester.pumpWidget(
      MaterialApp(home: BasketView(database: database)),
    );

    expect(find.text('Total: £19.50'), findsOneWidget);

    await tester.tap(find.text('Checkout'));
    await tester.pump();

    expect(basket.items, isEmpty);
    expect(basket.total, 0.0);
    expect(find.text('Your basket is empty.'), findsOneWidget);
    expect(
      find.text('Booking #1001 confirmed: £19.50'),
      findsOneWidget,
    );
  });

  testWidgets('Failed checkout keeps tickets and permits retry',
      (tester) async {
    basket.addTickets(weapons, 2);
    database.failSave = true;
    await tester.pumpWidget(MaterialApp(home: BasketView(database: database)));
    await tester.pumpAndSettle();
    expect(find.text('No bookings yet.'), findsOneWidget);

    await tester.tap(find.text('Checkout'));
    await tester.pump();
    expect(find.textContaining('Could not save booking'), findsOneWidget);
    expect(basket.items.single.quantity, 2);
    expect(database.bookings, isEmpty);

    database.failSave = false;
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    expect(database.bookings.single.summary, '2 x Weapons (2025)');
    expect(database.bookings.single.total, 13);
    expect(database.bookings.single.items.single.quantity, 2);
    expect(
        find.text('2 x Weapons (2025) at £6.50 each = £13.00'), findsOneWidget);
    expect(find.text('Booking #1001'), findsOneWidget);
  });

  testWidgets('History is newest first and retries a failed read',
      (tester) async {
    database.bookings.addAll([
      const Booking(
          bookingNumber: 1001, summary: 'Old', total: 6.5, date: 'Monday'),
      const Booking(
          bookingNumber: 1002, summary: 'New', total: 13, date: 'Tuesday'),
    ]);
    database.failRead = true;
    await tester.pumpWidget(MaterialApp(home: BasketView(database: database)));
    await tester.pumpAndSettle();
    expect(find.text('Could not load bookings.'), findsOneWidget);
    database.failRead = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Booking #1002')).dy,
        lessThan(tester.getTopLeft(find.text('Booking #1001')).dy));
    expect(find.textContaining('New'), findsOneWidget);
  });

  testWidgets('A keyed delete button removes only the middle film',
      (tester) async {
    const third = Movie(
        id: 'third',
        title: 'Third film',
        description: '',
        ageRating: 'PG',
        showtime: '20:00',
        ticketPrice: 6.5,
        posterPath: '');
    basket.addTickets(weapons, 1);
    basket.addTickets(digger, 1);
    basket.addTickets(third, 1);
    await tester.pumpWidget(MaterialApp(home: BasketView(database: database)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('remove-digger-2026')));
    await tester.pump();
    expect(find.text('Digger (2026)'), findsNothing);
    expect(find.text('Weapons (2025)'), findsOneWidget);
    expect(find.text('Third film'), findsOneWidget);
  });
}
