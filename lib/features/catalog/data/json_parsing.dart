/// Pemetaan nilai JSON yang toleran dipakai model katalog (tiket 06–07).
///
/// Backend Soundtix mengirim beberapa angka Postgres sebagai string
/// (`numeric`) dan ID sebagai angka maupun UUID; UI selalu butuh tipe Dart
/// yang konsisten.
String? idFromJson(Object? value) => value?.toString();

DateTime? dateFromJson(Object? value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

num numFromJson(Object? value) {
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '') ?? 0;
}

int intFromJson(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

/// Sama seperti [intFromJson], tetapi nilai hilang/tak terbaca tetap
/// `null` — dipakai field yang wajib ditandai "tidak diketahui", bukan
/// dinolkan diam-diam (mis. nominal respons checkout).
int? intOrNullFromJson(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

/// Koordinat desimal (redesign-05): backend dapat mengirim `num` maupun
/// string numerik Postgres (`numeric`); nilai hilang/tak terbaca tetap
/// `null` agar UI tahu koordinat tidak tersedia.
double? doubleOrNullFromJson(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString().trim() ?? '');
}

/// Nilai teks pertama yang tidak kosong dari [entry] untuk kunci-kunci
/// [keys] secara berurutan — probe kunci toleran bersama parser berbasis
/// objek (redesign-05 review): dipakai daftar teks maupun rundown.
String firstStringField(Map<dynamic, dynamic> entry, List<String> keys) {
  for (final key in keys) {
    final text = entry[key]?.toString().trim() ?? '';
    if (text.isNotEmpty) return text;
  }
  return '';
}

/// Daftar teks toleran untuk `facilities`/`rules` (redesign-05): entri
/// string dipakai apa adanya (di-trim, kosong dibuang); entri objek
/// diambil dari kunci nama yang dikenal backend (`name`/`nama`/dsk.);
/// nilai bukan daftar menghasilkan daftar kosong, bukan throw.
List<String> stringListFromJson(Object? value) {
  if (value == null) return const [];
  if (value is String) {
    final text = value.trim();
    return text.isEmpty ? const [] : [text];
  }
  if (value is! List) return const [];

  final result = <String>[];
  for (final entry in value) {
    final text = _stringListEntryText(entry);
    if (text != null && text.isNotEmpty) result.add(text);
  }
  return result;
}

String? _stringListEntryText(Object? entry) {
  if (entry == null) return null;
  if (entry is String) return entry.trim();
  if (entry is Map) {
    final text = firstStringField(entry, const [
      'name',
      'nama',
      'label',
      'title',
    ]);
    return text.isEmpty ? null : text;
  }
  return null;
}
