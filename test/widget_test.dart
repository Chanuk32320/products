import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:products/Service/Provider/productProvider.dart';
import 'package:products/main.dart';

void main() {
  testWidgets('App renders correctly', (WidgetTester tester) async {
    // Build app with Provider context
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProductProvider()),
        ],
        child: const MyApp(),
      ),
    );

    // Verify MyApp is rendered
    expect(find.byType(MyApp), findsOneWidget);
  });
}
