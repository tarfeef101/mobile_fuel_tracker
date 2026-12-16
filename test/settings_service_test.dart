import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fuel_tracker/services/settings_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('pinned currencies', () {
    test('defaults to empty when nothing is pinned', () async {
      final service = await SettingsService.create();
      expect(service.getPinnedCurrencies(), isEmpty);
    });

    test('toggle adds on pin and removes on unpin, preserving pin order',
        () async {
      final service = await SettingsService.create();
      await service.togglePinnedCurrency('GBP');
      await service.togglePinnedCurrency('SEK');
      await service.togglePinnedCurrency('EUR');
      expect(service.getPinnedCurrencies(), ['GBP', 'SEK', 'EUR']);
      await service.togglePinnedCurrency('SEK');
      expect(service.getPinnedCurrencies(), ['GBP', 'EUR']);
    });

    test('pins persist across service instances', () async {
      await (await SettingsService.create()).togglePinnedCurrency('GBP');
      final second = await SettingsService.create();
      expect(second.getPinnedCurrencies(), ['GBP']);
    });

    test('clearAllSettings clears pins', () async {
      final service = await SettingsService.create();
      await service.togglePinnedCurrency('GBP');
      await service.clearAllSettings();
      expect(service.getPinnedCurrencies(), isEmpty);
    });
  });
}
