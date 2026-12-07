import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vendas_app/src/application/ui/ui_config.dart';
import 'package:vendas_app/src/features/home/widgets/drawer.dart';
import 'package:vendas_app/src/features/settings/settings_viewmodel.dart';

void main() {
  testWidgets('drawer switch reflects and changes the app theme', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final settingsViewModel = SettingsViewModel(await SharedPreferences.getInstance());
    final scaffoldKey = GlobalKey<ScaffoldState>();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settingsViewModel,
        child: Consumer<SettingsViewModel>(
          builder: (context, settings, _) => MaterialApp(
            themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: UiConfig.lightTheme,
            darkTheme: UiConfig.darkTheme,
            home: Scaffold(key: scaffoldKey, drawer: const CustomDrawer()),
          ),
        ),
      ),
    );

    scaffoldKey.currentState!.openDrawer();
    await tester.pumpAndSettle();

    Brightness currentBrightness() => Theme.of(tester.element(find.byType(CustomDrawer))).brightness;
    bool switchValue() => tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;

    expect(switchValue(), isFalse);
    expect(find.byIcon(Icons.light_mode), findsOneWidget);
    expect(currentBrightness(), Brightness.light);

    await tester.tap(find.text('Modo Escuro'));
    await tester.pumpAndSettle();

    expect(settingsViewModel.isDarkMode, isTrue);
    expect(switchValue(), isTrue);
    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
    expect(currentBrightness(), Brightness.dark);
  });
}
