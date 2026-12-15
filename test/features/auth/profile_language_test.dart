import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/l10n/locale_provider.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/memory_locale_store.dart';
import '../../support/memory_token_store.dart';
import '../../support/test_app.dart';

/// Pengaturan bahasa (tiket 15): toggle di halaman Profil langsung mengubah
/// seluruh teks aplikasi dan pilihannya dipersistenkan di seam storage.
void main() {
  Map<String, Object?> profileJson() => {
    'id': 'user-1',
    'email': 'buyer@soundtix.id',
    'username': 'Budi Santoso',
    'no_hp': '08123456789',
    'role': 'customer',
  };

  Future<ProviderContainer> pumpProfile(
    WidgetTester tester, {
    required MemoryLocaleStore store,
  }) =>
      pumpAfterglowApp(
        tester,
        adapter: FakeHttpAdapter(200, profileJson()),
        tokenStore: MemoryTokenStore(
          accessToken: 'access-1',
          refreshToken: 'refresh-1',
        ),
        location: '/profile',
        localeStore: store,
      );

  Future<void> tapLanguage(WidgetTester tester, String key) async {
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('toggle di pengaturan langsung mengubah teks & menyimpan pilihan',
      (tester) async {
    final store = MemoryLocaleStore();
    final container = await pumpProfile(tester, store: store);

    expect(find.text('Ganti bahasa'), findsOneWidget);
    expect(find.byKey(const Key('languageOptionId')), findsOneWidget);
    expect(find.byKey(const Key('languageOptionEn')), findsOneWidget);
    expect(find.text('Edit profil'), findsOneWidget);

    await tapLanguage(tester, 'languageOptionEn');

    expect(container.read(localeControllerProvider), const Locale('en'));
    expect(store.languageCode, 'en');
    // Judul app bar + label navigasi ikut berubah: berlaku di seluruh app.
    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Profil'), findsNothing);
    expect(find.text('Ganti bahasa'), findsNothing);

    await tapLanguage(tester, 'languageOptionId');

    expect(container.read(localeControllerProvider), const Locale('id'));
    expect(store.languageCode, 'id');
    expect(find.text('Profil'), findsWidgets);
    expect(find.text('Profile'), findsNothing);
  });

  testWidgets('bahasa tersimpan dipakai saat aplikasi dibuka ulang', (
    tester,
  ) async {
    final store = MemoryLocaleStore();
    await store.writeLanguageCode('en');

    await pumpProfile(tester, store: store);

    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Change language'), findsOneWidget);
  });
}
