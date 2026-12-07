import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vendas_app/src/features/settings/settings_viewmodel.dart';

void main() {
  test('keeps the chosen theme after the app is reopened', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await SettingsViewModel(preferences).toggleTheme();

    expect(SettingsViewModel(preferences).isDarkMode, isTrue);
  });
}
