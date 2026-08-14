import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:products/main.dart';

void main() {
  testWidgets('App renders correctly', (WidgetTester tester) async {
    // Build app with Riverpod ProviderScope
    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(),
      ),
    );

    // Verify MyApp is rendered
    expect(find.byType(MyApp), findsOneWidget);
  });
}
