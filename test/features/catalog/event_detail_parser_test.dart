import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/features/catalog/data/event_detail.dart';

import '../../support/catalog_fixtures.dart';

/// Unit test parser field baru detail event (redesign-05): `lineup`
/// (objek `{name, role, time}` sesuai wire backend), `rundown`
/// (`{time, title, description}`), `facilities`, `rules`, dan koordinat
/// GPS dari `GET /events/{id}` — termasuk toleransi bentuk lama dan
/// nilai kosong.
void main() {
  group('EventDetail parser — field baru redesign-05', () {
    test('memetakan lineup, rundown, facilities, rules, dan koordinat', () {
      final event = EventDetail.fromJson(eventDetailJson());

      expect(event.lineup, [
        const EventLineupItem(
          name: 'Sheila on 7',
          role: 'Main Headliner',
          time: '21:30 WIB',
        ),
        const EventLineupItem(
          name: 'Tulus',
          role: 'Co-Headliner',
          time: '20:00 WIB',
        ),
        const EventLineupItem(
          name: 'Hindia',
          role: 'Special Act',
          time: '18:45 WIB',
        ),
      ]);
      expect(event.rundown, [
        const EventRundownItem(
          time: '19:00',
          title: 'Open gate',
          description: 'Pintu arena dibuka untuk penukaran tiket.',
        ),
      ]);
      expect(event.facilities, ['Parkir', 'Toilet']);
      expect(event.rules, ['Dilarang membawa makanan dari luar']);
      expect(event.latitude, -6.2186);
      expect(event.longitude, 106.8026);
      expect(event.hasCoordinates, isTrue);
      // Tombol rute membuka directions Google Maps menuju koordinat.
      expect(event.directionsUrl.toString(), contains('/maps/dir/'));
      expect(event.directionsUrl.toString(), contains('-6.2186'));
      expect(event.directionsUrl.toString(), contains('106.8026'));
    });

    test('koordinat string numerik Postgres diterima', () {
      final event = EventDetail.fromJson(
        eventDetailJson(latitude: '-6.2186', longitude: '106.8026'),
      );

      expect(event.latitude, -6.2186);
      expect(event.longitude, 106.8026);
      expect(event.hasCoordinates, isTrue);
    });

    test('alias latitude/longitude dinormalisasi ke lat/lng', () {
      final json = eventDetailJson()
        ..remove('lat')
        ..remove('lng')
        ..addAll({'latitude': -6.2186, 'longitude': 106.8026});

      final event = EventDetail.fromJson(json);

      expect(event.latitude, -6.2186);
      expect(event.longitude, 106.8026);
      expect(event.hasCoordinates, isTrue);
    });

    test('field hilang menghasilkan daftar kosong dan tanpa koordinat', () {
      final json = eventDetailJson(
        lineup: [],
        rundown: [],
        facilities: [],
        rules: [],
        latitude: null,
        longitude: null,
      );

      final event = EventDetail.fromJson(json);

      expect(event.lineup, isEmpty);
      expect(event.rundown, isEmpty);
      expect(event.facilities, isEmpty);
      expect(event.rules, isEmpty);
      expect(event.latitude, isNull);
      expect(event.longitude, isNull);
      expect(event.hasCoordinates, isFalse);
      expect(event.directionsUrl, isNull);
    });

    test('entri lineup string dan kunci alias rundown diterima', () {
      final event = EventDetail.fromJson(
        eventDetailJson(
          lineup: [
            {'nama': 'Hindia'},
            'Sheila on 7',
            '  ',
          ],
          facilities: [
            {'nama': 'Parkir'},
            {'label': 'Toilet'},
          ],
          rules: [
            {'title': 'Dilarang membawa makanan dari luar'},
          ],
          rundown: [
            {'time': '18:30', 'title': 'Open gate'},
            {'waktu': '20:00', 'acara': 'Penampilan Hindia'},
            'Sesi foto',
            {'time': '', 'title': ''},
          ],
        ),
      );

      expect(event.lineup, [
        const EventLineupItem(name: 'Hindia'),
        const EventLineupItem(name: 'Sheila on 7'),
      ]);
      expect(event.facilities, ['Parkir', 'Toilet']);
      expect(event.rules, ['Dilarang membawa makanan dari luar']);
      expect(event.rundown, [
        const EventRundownItem(time: '18:30', title: 'Open gate'),
        const EventRundownItem(time: '20:00', title: 'Penampilan Hindia'),
        const EventRundownItem(title: 'Sesi foto'),
      ]);
    });

    test('resolvedLineup jatuh ke field artis bila lineup kosong', () {
      final event = EventDetail.fromJson(eventDetailJson(lineup: []));

      expect(event.resolvedLineup, [
        const EventLineupItem(name: 'Sheila on 7'),
        const EventLineupItem(name: 'Tulus'),
        const EventLineupItem(name: 'Hindia'),
      ]);
    });

    test('bentuk tak dikenal tidak melempar dan menghasilkan kosong', () {
      final json = eventDetailJson()
        ..['lineup'] = null
        ..['rundown'] = 'bukan daftar'
        ..['facilities'] = 42
        ..['rules'] = null;

      final event = EventDetail.fromJson(json);

      expect(event.lineup, isEmpty);
      // String rundown polos ditoleransi sebagai satu baris tanpa waktu.
      expect(event.rundown, [const EventRundownItem(title: 'bukan daftar')]);
      expect(event.facilities, isEmpty);
      expect(event.rules, isEmpty);
    });
  });
}
