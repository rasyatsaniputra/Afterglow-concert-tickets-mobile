import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/l10n/locale_provider.dart';
import 'package:afterglow_mobile/core/l10n/locale_store.dart';

import '../../support/memory_locale_store.dart';

/// Persistensi bahasa (tiket 15) diuji di seam storage: pilihan dibaca saat
/// aplikasi mulai dan ditulis saat user mengganti bahasa. Test memakai
/// [MemoryLocaleStore] supaya tidak bergantung pada plugin native.
void main() {
  ProviderContainer containerFor(LocaleStore store) => ProviderContainer(
    overrides: [localeStoreProvider.overrideWithValue(store)],
  );

  test('restore memulihkan English yang tersimpan sebelum app dibuka', () async {
    final store = MemoryLocaleStore();
    await store.writeLanguageCode('en');
    final container = containerFor(store);
    addTearDown(container.dispose);

    await container.read(localeControllerProvider.notifier).restore();

    expect(container.read(localeControllerProvider), const Locale('en'));
  });

  test('setLocale menyimpan pilihan untuk dibaca container setelah restart',
      () async {
    final store = MemoryLocaleStore();
    final firstRun = containerFor(store);
    addTearDown(firstRun.dispose);

    await firstRun.read(
      localeControllerProvider.notifier,
    ).setLocale(const Locale('en'));

    expect(store.languageCode, 'en');
    final restarted = containerFor(store);
    addTearDown(restarted.dispose);
    await restarted.read(localeControllerProvider.notifier).restore();
    expect(restarted.read(localeControllerProvider), const Locale('en'));
  });

  test('gagal menyimpan tidak meninggalkan pilihan yang tampak tersimpan',
      () async {
    final store = MemoryLocaleStore(failWrites: true);
    final container = containerFor(store);
    addTearDown(container.dispose);

    final saved = await container.read(
      localeControllerProvider.notifier,
    ).setLocale(const Locale('en'));

    expect(saved, isFalse);
    expect(container.read(localeControllerProvider), const Locale('id'));
  });

  test('nilai tersimpan yang tidak dikenal jatuh ke Indonesia', () async {
    final store = MemoryLocaleStore();
    await store.writeLanguageCode('fr');
    final container = containerFor(store);
    addTearDown(container.dispose);

    await container.read(localeControllerProvider.notifier).restore();

    expect(container.read(localeControllerProvider), const Locale('id'));
  });
}
