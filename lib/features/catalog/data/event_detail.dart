import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_parsing.dart';

part 'event_detail.freezed.dart';
part 'event_detail.g.dart';

/// Detail event lengkap dari `GET /events/:id` (tiket 07).
///
/// Backend menghitung agregat kuota dan menyertakan `categories` pada
/// respons yang sama, jadi layar detail tidak perlu memanggil endpoint
/// kategori terpisah.
@freezed
abstract class EventDetail with _$EventDetail {
  const factory EventDetail({
    @JsonKey(fromJson: idFromJson) String? id,
    @JsonKey(name: 'nama_event') @Default('') String name,
    @JsonKey(name: 'deskripsi') @Default('') String description,
    @JsonKey(name: 'artis') @Default('') String artist,

    /// Alamat venue — backend menyebutnya `alamat`.
    @JsonKey(name: 'alamat') @Default('') String venue,
    @JsonKey(name: 'kota') String? city,
    String? genre,
    @JsonKey(name: 'poster_url') String? posterUrl,
    @JsonKey(name: 'tanggal_mulai', fromJson: dateFromJson) DateTime? startsAt,
    @JsonKey(name: 'tanggal_selesai', fromJson: dateFromJson) DateTime? endsAt,
    @JsonKey(name: 'kapasitas_venue', fromJson: intFromJson)
    @Default(0)
    int capacity,
    @JsonKey(name: 'organizer_id', fromJson: idFromJson) String? organizerId,
    @JsonKey(name: 'organization_name') String? organizationName,
    @JsonKey(name: 'total_quota', fromJson: intFromJson)
    @Default(0)
    int totalQuota,
    @JsonKey(name: 'sold_quota', fromJson: intFromJson)
    @Default(0)
    int soldQuota,
    @JsonKey(name: 'available_quota', fromJson: intFromJson)
    @Default(0)
    int availableQuota,
    @JsonKey(name: 'is_sold_out') @Default(false) bool soldOut,
    @JsonKey(name: 'occupancy_percent', fromJson: intFromJson)
    @Default(0)
    int occupancyPercent,
    @JsonKey(name: 'is_bookmarked') @Default(false) bool bookmarked,
    @Default(<TicketCategory>[]) List<TicketCategory> categories,

    /// Artis pengisi acara per entri objek `{name, role, time}` sesuai
    /// wire backend (redesign-05); entri string polos ditoleransi parser.
    @JsonKey(name: 'lineup', fromJson: lineupItemsFromJson)
    @Default(<EventLineupItem>[])
    List<EventLineupItem> lineup,

    /// Jadwal acara terstruktur (`time` + `title` + `description`).
    @JsonKey(name: 'rundown', fromJson: rundownItemsFromJson)
    @Default(<EventRundownItem>[])
    List<EventRundownItem> rundown,

    /// Fasilitas venue yang dicantumkan promotor.
    @JsonKey(name: 'facilities', fromJson: stringListFromJson)
    @Default(<String>[])
    List<String> facilities,

    /// Syarat/ketentuan penonton yang dicantumkan promotor.
    @JsonKey(name: 'rules', fromJson: stringListFromJson)
    @Default(<String>[])
    List<String> rules,

    /// Koordinat GPS venue — wire backend `lat`/`lng` (alias
    /// `latitude`/`longitude` dinormalisasi di [EventDetail.fromJson]).
    @JsonKey(name: 'lat', fromJson: doubleOrNullFromJson) double? latitude,
    @JsonKey(name: 'lng', fromJson: doubleOrNullFromJson) double? longitude,
  }) = _EventDetail;

  factory EventDetail.fromJson(Map<String, Object?> json) =>
      _$EventDetailFromJson(_withCoordinateAliases(json));
}

extension EventDetailX on EventDetail {
  /// Line-up efektif untuk tab Line-up: `lineup` bila ada, selain itu
  /// field `artis` lama (string koma) yang dipisah menjadi entri nama.
  List<EventLineupItem> get resolvedLineup {
    if (lineup.isNotEmpty) return lineup;
    return [
      for (final name in artist.split(','))
        if (name.trim().isNotEmpty) EventLineupItem(name: name.trim()),
    ];
  }

  bool get hasCoordinates => latitude != null && longitude != null;

  /// URL rute Google Maps (directions) menuju koordinat venue; null bila
  /// koordinat tidak tersedia (tombol rute hanya tampil bila ada —
  /// redesign-05).
  Uri? get directionsUrl {
    if (!hasCoordinates) return null;
    return Uri(
      scheme: 'https',
      host: 'www.google.com',
      path: '/maps/dir/',
      queryParameters: {'api': '1', 'destination': '$latitude,$longitude'},
    );
  }
}

/// Normalisasi alias koordinat sebelum parse ter-generate (redesign-05):
/// wire utama `lat`/`lng`; alias `latitude`/`longitude` dari tiket.
Map<String, Object?> _withCoordinateAliases(Map<String, Object?> json) {
  final latitude = json['lat'] ?? json['latitude'];
  final longitude = json['lng'] ?? json['longitude'];
  if (identical(latitude, json['lat']) && identical(longitude, json['lng'])) {
    return json;
  }
  return {...json, 'lat': latitude, 'lng': longitude};
}

/// Satu artis pada line-up (`GET /events/:id` → `lineup[]`): nama panggung
/// beserta peran dan jadwal tampil dari wire backend `{name, role, time}`.
@freezed
abstract class EventLineupItem with _$EventLineupItem {
  const factory EventLineupItem({
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'role') @Default('') String role,
    @JsonKey(name: 'time') @Default('') String time,
  }) = _EventLineupItem;

  factory EventLineupItem.fromJson(Map<String, Object?> json) =>
      _$EventLineupItemFromJson(json);
}

/// Parser tolerant `lineup` (redesign-05): entri objek diambil dari kunci
/// `name`/`role`/`time` (alias `nama` untuk nama); entri string polos
/// menjadi nama tanpa peran; entri tanpa nama dibuang dan bentuk tak
/// dikenal menghasilkan daftar kosong.
List<EventLineupItem> lineupItemsFromJson(Object? value) {
  if (value == null) return const [];
  if (value is String) {
    final name = value.trim();
    return name.isEmpty ? const [] : [EventLineupItem(name: name)];
  }
  if (value is! List) return const [];

  final result = <EventLineupItem>[];
  for (final entry in value) {
    if (entry is Map) {
      final name = firstStringField(entry, const ['name', 'nama']);
      if (name.isEmpty) continue;
      result.add(
        EventLineupItem(
          name: name,
          role: firstStringField(entry, const ['role']),
          time: firstStringField(entry, const ['time', 'waktu']),
        ),
      );
    } else if (entry is String) {
      final name = entry.trim();
      if (name.isNotEmpty) result.add(EventLineupItem(name: name));
    }
  }
  return result;
}

/// Satu baris rundown (`GET /events/:id` → `rundown[]`): jadwal singkat
/// acara panggung sesuai wire backend `{time, title, description}`.
@freezed
abstract class EventRundownItem with _$EventRundownItem {
  const factory EventRundownItem({
    @JsonKey(name: 'time') @Default('') String time,
    @JsonKey(name: 'title') @Default('') String title,
    @JsonKey(name: 'description') @Default('') String description,
  }) = _EventRundownItem;

  factory EventRundownItem.fromJson(Map<String, Object?> json) =>
      _$EventRundownItemFromJson(json);
}

/// Parser tolerant `rundown` (redesign-05): daftar objek diambil dari
/// kunci kanonis `time`/`title`/`description` dengan alias Indonesia
/// `waktu`/`acara` sebagai cadangan; entri string polos menjadi judul
/// tanpa waktu; entri kosong dibuang dan bentuk tak dikenal menghasilkan
/// daftar kosong.
List<EventRundownItem> rundownItemsFromJson(Object? value) {
  if (value == null) return const [];
  if (value is String) {
    final title = value.trim();
    return title.isEmpty ? const [] : [EventRundownItem(title: title)];
  }
  if (value is! List) return const [];

  final result = <EventRundownItem>[];
  for (final entry in value) {
    if (entry is Map) {
      final time = firstStringField(entry, const ['time', 'waktu', 'jam']);
      final title = firstStringField(entry, const [
        'title',
        'acara',
        'name',
        'nama',
      ]);
      if (time.isEmpty && title.isEmpty) continue;
      result.add(
        EventRundownItem(
          time: time,
          title: title,
          description: firstStringField(entry, const [
            'description',
            'deskripsi',
          ]),
        ),
      );
    } else if (entry is String) {
      final title = entry.trim();
      if (title.isNotEmpty) result.add(EventRundownItem(title: title));
    }
  }
  return result;
}

/// Satu kategori tiket pada detail event — read-only untuk ticket 07.
/// Kuota tersedia dihitung backend (`kuota_total - hold - terjual - komplimen`).
@freezed
abstract class TicketCategory with _$TicketCategory {
  const factory TicketCategory({
    @JsonKey(fromJson: idFromJson) String? id,
    @JsonKey(name: 'nama_kategori') @Default('') String name,
    @JsonKey(name: 'harga', fromJson: numFromJson) @Default(0) num price,
    @JsonKey(name: 'kuota_total', fromJson: intFromJson)
    @Default(0)
    int quotaTotal,
    @JsonKey(name: 'kuota_terjual', fromJson: intFromJson)
    @Default(0)
    int quotaSold,
    @JsonKey(name: 'kuota_tersedia', fromJson: intFromJson)
    @Default(0)
    int quotaAvailable,
    @JsonKey(name: 'max_per_transaksi', fromJson: intFromJson)
    @Default(0)
    int maxPerTransaction,
  }) = _TicketCategory;

  factory TicketCategory.fromJson(Map<String, Object?> json) =>
      _$TicketCategoryFromJson(json);
}

/// Profil publik penyelenggara dari `GET /organizers/:id`.
@freezed
abstract class OrganizerProfile with _$OrganizerProfile {
  const factory OrganizerProfile({
    @JsonKey(fromJson: idFromJson) String? id,
    @JsonKey(name: 'organization_name') @Default('') String name,
    @JsonKey(name: 'verification_status') String? verificationStatus,
    @JsonKey(name: 'created_at', fromJson: dateFromJson) DateTime? createdAt,
  }) = _OrganizerProfile;

  factory OrganizerProfile.fromJson(Map<String, Object?> json) =>
      _$OrganizerProfileFromJson(json);
}
