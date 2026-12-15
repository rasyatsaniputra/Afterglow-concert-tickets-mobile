import 'package:afterglow_mobile/core/l10n/locale_store.dart';

/// [LocaleStore] di memori untuk test — menggantikan penyimpanan platform
/// di seam storage, tanpa plugin native.
class MemoryLocaleStore implements LocaleStore {
  MemoryLocaleStore({this.failWrites = false});

  final bool failWrites;

  String? _languageCode;

  String? get languageCode => _languageCode;

  @override
  Future<String?> readLanguageCode() async => _languageCode;

  @override
  Future<void> writeLanguageCode(String code) async {
    if (failWrites) throw StateError('penyimpanan bahasa gagal');
    _languageCode = code;
  }
}
