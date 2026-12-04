import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  testWidgets('Light mode applies immediately and survives rebuilding the app',
      (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    Finder home() => find.byType(HomeView);
    Brightness brightness(Finder target) =>
        Theme.of(tester.element(target)).brightness;

    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();
    expect(brightness(home()), Brightness.dark);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Settings'));
    await tester.pumpAndSettle();

    final toggle = find.byKey(const ValueKey('light-mode'));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(brightness(toggle), Brightness.light);
    expect(await SharedPreferencesAsync().getBool(prefLightMode), true);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();
    expect(brightness(home()), Brightness.light);
    expect(find.text('Weapons (2025)'), findsOneWidget);
  });

  testWidgets('A failed appearance write leaves the switch unchanged',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      home: SettingsView(
          onLightModeChanged: (_) async => throw StateError('Write failed')),
    ));
    final toggle = find.byKey(const ValueKey('light-mode'));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pump();
    expect(tester.widget<SwitchListTile>(toggle).value, false);
    expect(find.textContaining('Could not save appearance'), findsOneWidget);
  });
}
