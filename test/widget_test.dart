import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:products/bloc/product/product_bloc.dart';
import 'package:products/bloc/search/search_bloc.dart';
import 'package:products/bloc/category/category_bloc.dart';
import 'package:products/bloc/product_detail/product_detail_bloc.dart';
import 'package:products/main.dart';

void main() {
  testWidgets('App renders correctly', (WidgetTester tester) async {
    // Build app with BLoC context
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ProductBloc()),
          BlocProvider(create: (_) => SearchBloc()),
          BlocProvider(create: (_) => CategoryBloc()),
          BlocProvider(create: (_) => ProductDetailBloc()),
        ],
        child: const MyApp(),
      ),
    );

    // Verify MyApp is rendered
    expect(find.byType(MyApp), findsOneWidget);
  });
}
