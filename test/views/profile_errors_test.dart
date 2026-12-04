import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';
import 'package:southsea_cinema/views/settings_view.dart';

final class UnavailablePreferences extends InMemorySharedPreferencesAsync {
  UnavailablePreferences() : super.empty();

  @override
  Future<String?> getString(
          String key, SharedPreferencesOptions options) async =>
      throw StateError('Read unavailable');

  @override
  Future<bool> setString(
          String key, String value, SharedPreferencesOptions options) async =>
      throw StateError('Write unavailable');
}

void main() {
  testWidgets('Profile errors remain visible and preserve the typed name',
      (tester) async {
    SharedPreferencesAsyncPlatform.instance = UnavailablePreferences();
    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not load settings'), findsOneWidget);

    final name = find.widgetWithText(TextField, 'Full name');
    await tester.enterText(name, 'Alex');
    final save = find.text('Save Settings');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not save settings'), findsOneWidget);
    expect(tester.widget<TextField>(name).controller?.text, 'Alex');
  });
}
