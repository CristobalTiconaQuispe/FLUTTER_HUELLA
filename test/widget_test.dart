import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:app/app.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/task_provider.dart';
import 'package:app/providers/theme_provider.dart';

void main() {
  testWidgets('App renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => TaskProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: const App(),
      ),
    );
    expect(find.text('Enterprise App'), findsOneWidget);
  });
}
