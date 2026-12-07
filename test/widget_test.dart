import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vendas_app/src/app.dart';
import 'package:vendas_app/src/services/app_database.dart';

void main() {
  testWidgets('App initialization test', (WidgetTester tester) async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final database = (await tester.runAsync(() => openAppDatabase(path: inMemoryDatabasePath)))!;

    // Build our app and trigger a frame.
    await tester.pumpWidget(App(database: database));

    // Verify that our initial text is shown.
    expect(find.text('Vendas App'), findsOneWidget);

    await tester.runAsync(database.close);
  });
}
