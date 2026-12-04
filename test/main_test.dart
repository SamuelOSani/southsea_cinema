import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/main.dart';

void main() {
  test('Only Android can open the SQLite app', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      expect(isSupportedPlatform(), platform == TargetPlatform.android);
    }
  });

  testWidgets('Unsupported platforms receive Android instructions',
      (tester) async {
    await tester.pumpWidget(const UnsupportedPlatformApp());
    expect(find.textContaining('Android emulator'), findsOneWidget);
  });
}
