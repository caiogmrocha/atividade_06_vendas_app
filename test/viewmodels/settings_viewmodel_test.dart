import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vendas_app/src/features/settings/settings_viewmodel.dart';

void main() {
  Future<SettingsViewModel> createViewModel(Map<String, Object> savedValues) async {
    SharedPreferences.setMockInitialValues(savedValues);
    return SettingsViewModel(await SharedPreferences.getInstance());
  }

  test('starts in light mode when there is no saved preference', () async {
    final viewModel = await createViewModel({});

    expect(viewModel.isDarkMode, isFalse);
  });

  test('restores the saved dark mode preference', () async {
    final viewModel = await createViewModel({SettingsViewModel.darkModeKey: true});

    expect(viewModel.isDarkMode, isTrue);
  });

  test('toggleTheme switches the theme, notifies listeners and saves the choice', () async {
    final viewModel = await createViewModel({});
    var notifications = 0;
    viewModel.addListener(() => notifications++);

    await viewModel.toggleTheme();

    expect(viewModel.isDarkMode, isTrue);
    expect(notifications, 1);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(SettingsViewModel.darkModeKey), isTrue);

    await viewModel.toggleTheme();

    expect(viewModel.isDarkMode, isFalse);
    expect(notifications, 2);
    expect(preferences.getBool(SettingsViewModel.darkModeKey), isFalse);
  });
}
