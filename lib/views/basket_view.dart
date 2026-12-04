import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class BasketView extends StatefulWidget {
  const BasketView({super.key, this.database});

  final CinemaDatabase? database;

  @override
  State<BasketView> createState() => _BasketViewState();
}

class _BasketViewState extends State<BasketView> {
  final _basket = BasketRepository.instance;
  CinemaDatabase get _database => widget.database ?? CinemaDatabase.instance;
  late Future<List<Booking>> _history;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _history = _database.getAllBookings();
  }

  Future<void> _checkout() async {
    if (_saving || _basket.items.isEmpty) return;
    final items = _basket.items;
    final total = _basket.total;
    final now = DateTime.now();
    final date = MaterialLocalizations.of(context).formatShortDate(now);
    final time = TimeOfDay.fromDateTime(now).format(context);
    setState(() => _saving = true);

    try {
      final booking = await _database.saveBooking(
        summary: items
            .map((item) => '${item.quantity} x ${item.movie.title}')
            .join(', '),
        total: total,
        items: items
            .map((item) => BookingItem(
                  filmTitle: item.movie.title,
                  quantity: item.quantity,
                  unitPrice: item.movie.ticketPrice,
                ))
            .toList(),
        date: '$date $time',
      );
      _basket.clear();
      if (!mounted) return;
      setState(() {
        _history = _database.getAllBookings();
      });
      final messenger = ScaffoldMessenger.of(context);
      messenger.removeCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(
            'Booking #${booking.bookingNumber} confirmed: £${total.toStringAsFixed(2)}'),
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Could not save booking. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _basket.items;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('My Basket')),
        drawer: _saving ? null : const NavDrawer(),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (items.isEmpty) const Text('Your basket is empty.'),
            for (final item in items)
              Card(
                color: context.cinemaCard,
                child: ListTile(
                  title: Text(item.movie.title,
                      style: TextStyle(
                          color: context.cinemaText,
                          fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    '${item.quantity} ticket(s) at ${item.movie.formattedPrice} each\n'
                    '£${item.lineTotal.toStringAsFixed(2)}',
                    style: TextStyle(color: context.cinemaMutedText),
                  ),
                  trailing: IconButton(
                    key: ValueKey('remove-${item.movie.id}'),
                    tooltip: 'Remove ${item.movie.title}',
                    icon:
                        Icon(Icons.delete_outline, color: context.cinemaAccent),
                    onPressed: _saving
                        ? null
                        : () =>
                            setState(() => _basket.removeMovie(item.movie.id)),
                  ),
                ),
              ),
            if (items.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text('Total: £${_basket.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
              ),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  PrimaryButton(
                      label: _saving ? 'Saving…' : 'Checkout',
                      onPressed: _saving ? null : _checkout),
                  PrimaryButton(
                      label: 'Clear Basket',
                      onPressed:
                          _saving ? null : () => setState(_basket.clear)),
                ],
              ),
            ],
            const Divider(height: 32),
            Text('Past bookings',
                style: Theme.of(context).textTheme.titleLarge),
            FutureBuilder<List<Booking>>(
              future: _history,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Could not load bookings.'),
                      TextButton(
                        onPressed: () {
                          final history = _database.getAllBookings();
                          setState(() {
                            _history = history;
                          });
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  );
                }
                final bookings = snapshot.requireData;
                if (bookings.isEmpty) return const Text('No bookings yet.');
                return Column(
                  children: [
                    for (final booking in bookings)
                      ListTile(
                        title: Text('Booking #${booking.bookingNumber}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (booking.items.isEmpty) Text(booking.summary),
                            for (final item in booking.items)
                              Text('${item.quantity} x ${item.filmTitle} '
                                  'at £${item.unitPrice.toStringAsFixed(2)} each '
                                  '= £${item.lineTotal.toStringAsFixed(2)}'),
                            Text(booking.date),
                            Text('Total: £${booking.total.toStringAsFixed(2)}'),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
