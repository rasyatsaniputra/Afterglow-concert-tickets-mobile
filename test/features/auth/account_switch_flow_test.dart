import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/auth/session_controller.dart';
import 'package:afterglow_mobile/core/network/api_client.dart';
import 'package:afterglow_mobile/core/network/providers.dart';
import 'package:afterglow_mobile/features/auth/presentation/profile_controller.dart';
import 'package:afterglow_mobile/features/catalog/presentation/event_detail_controller.dart';
import 'package:afterglow_mobile/features/checkout/presentation/checkout_controller.dart';
import 'package:afterglow_mobile/features/e_ticket/presentation/e_ticket_controller.dart';
import 'package:afterglow_mobile/features/e_ticket/presentation/ticket_list_screen.dart';
import 'package:afterglow_mobile/features/history/presentation/history_controllers.dart';
import 'package:afterglow_mobile/features/order_active/presentation/order_active_controller.dart';

import '../../support/catalog_fixtures.dart';
import '../../support/eticket_fixtures.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/history_fixtures.dart';
import '../../support/memory_token_store.dart';
import '../../support/order_active_fixtures.dart';
import '../../support/profile_fixtures.dart';
import '../../support/sign_in_helpers.dart';
import '../../support/test_app.dart';

/// Issue 08: akhir sesi membersihkan data per-Akun. Sign in Akun B di
/// perangkat yang sama tidak pernah melihat satu frame pun data Akun A —
/// diuji di seam provider (state semua controller per-Akun) dan lewat alur
/// widget penuh (tab Tiket & Riwayat).
void main() {
  ProviderContainer containerWith(FakeHttpAdapter adapter) {
    final store = MemoryTokenStore();
    final container = ProviderContainer(
      overrides: [
        tokenStoreProvider.overrideWithValue(store),
        apiClientProvider.overrideWithValue(
          ApiClient(adapter: adapter, tokenStore: store),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<ProviderContainer> signedInContainer(FakeHttpAdapter adapter) async {
    final container = containerWith(adapter);
    await container.read(sessionControllerProvider.notifier).markSignedIn();
    return container;
  }

  Future<void> signOut(ProviderContainer container) async {
    await container.read(sessionControllerProvider.notifier).markSignedOut();
    // Listener sesi mengubah state pada microtask berikutnya.
    await Future<void>.delayed(Duration.zero);
  }

  group('Akhir sesi mengosongkan provider per-Akun', () {
    test('daftar & detail e-tiket', () async {
      final listContainer = await signedInContainer(
        FakeHttpAdapter(200, ticketListResponse()),
      );
      await listContainer.read(eticketListControllerProvider.notifier).load();
      expect(
        listContainer.read(eticketListControllerProvider),
        isA<EticketListReady>(),
      );
      await signOut(listContainer);
      expect(
        listContainer.read(eticketListControllerProvider),
        isA<EticketListLoading>(),
      );

      final detailContainer = await signedInContainer(
        FakeHttpAdapter(200, ticketDetailResponse()),
      );
      await detailContainer
          .read(eticketDetailControllerProvider.notifier)
          .load('TKT-0123456789ABCDEF01234567');
      expect(
        detailContainer.read(eticketDetailControllerProvider),
        isA<EticketDetailReady>(),
      );
      await signOut(detailContainer);
      expect(
        detailContainer.read(eticketDetailControllerProvider),
        isA<EticketDetailLoading>(),
      );
    });

    test('riwayat, detail riwayat, dan refund', () async {
      final listContainer = await signedInContainer(
        FakeHttpAdapter(200, historyListResponse()),
      );
      await listContainer.read(historyListControllerProvider.notifier).load();
      expect(
        listContainer.read(historyListControllerProvider),
        isA<HistoryListReady>(),
      );
      await signOut(listContainer);
      expect(
        listContainer.read(historyListControllerProvider),
        isA<HistoryListLoading>(),
      );

      final detailAdapter = FakeHttpAdapter.queue([
        FakeResponse(200, orderHistoryDetailResponse()),
        FakeResponse(200, historyReceiptResponse()),
      ]);
      final detailContainer = await signedInContainer(detailAdapter);
      await detailContainer
          .read(historyDetailControllerProvider.notifier)
          .load('ORD-20261128-A1B2C3D4');
      await Future<void>.delayed(Duration.zero);
      expect(
        detailContainer.read(historyDetailControllerProvider),
        isA<HistoryDetailReady>(),
      );
      await signOut(detailContainer);
      expect(
        detailContainer.read(historyDetailControllerProvider),
        isA<HistoryDetailLoading>(),
      );

      final refundContainer = await signedInContainer(
        FakeHttpAdapter(200, refundListResponse()),
      );
      await refundContainer.read(refundListControllerProvider.notifier).load();
      expect(
        refundContainer.read(refundListControllerProvider),
        isA<RefundListReady>(),
      );
      await signOut(refundContainer);
      expect(
        refundContainer.read(refundListControllerProvider),
        isA<RefundListLoading>(),
      );
    });

    test('order aktif', () async {
      final adapter = FakeHttpAdapter.queue([
        FakeResponse(200, activeOrderResponse()),
        FakeResponse(200, orderDetailResponse()),
      ]);
      final container = await signedInContainer(adapter);
      await container.read(orderActiveControllerProvider.notifier).load();
      expect(
        container.read(orderActiveControllerProvider),
        isA<ActiveOrderReady>(),
      );

      await signOut(container);
      expect(
        container.read(orderActiveControllerProvider),
        isA<ActiveOrderLoading>(),
      );
    });

    test('profil', () async {
      final container = await signedInContainer(
        FakeHttpAdapter(200, profileResponse()),
      );
      await container.read(profileControllerProvider.notifier).load();
      expect(container.read(profileControllerProvider), isA<ProfileReady>());

      await signOut(container);
      expect(container.read(profileControllerProvider), isA<ProfileLoading>());
    });

    test('checkout & detail event (flag bookmark per-Akun)', () async {
      final checkoutContainer = await signedInContainer(
        FakeHttpAdapter(200, eventDetailResponse()),
      );
      await checkoutContainer
          .read(checkoutControllerProvider('1').notifier)
          .load();
      expect(
        checkoutContainer.read(checkoutControllerProvider('1')),
        isA<CheckoutReady>(),
      );
      await signOut(checkoutContainer);
      expect(
        checkoutContainer.read(checkoutControllerProvider('1')),
        isA<CheckoutLoading>(),
      );

      final detailAdapter = FakeHttpAdapter.queue([
        FakeResponse(200, eventDetailResponse()),
        FakeResponse(200, organizerResponse()),
      ]);
      final detailContainer = await signedInContainer(detailAdapter);
      await detailContainer
          .read(eventDetailControllerProvider('1').notifier)
          .load();
      expect(
        detailContainer.read(eventDetailControllerProvider('1')),
        isA<EventDetailReady>(),
      );
      await signOut(detailContainer);
      expect(
        detailContainer.read(eventDetailControllerProvider('1')),
        isA<EventDetailLoading>(),
      );
    });

    test(
      'respons lambat akun lama tidak menghidupkan kembali datanya',
      () async {
        final adapter = FakeHttpAdapter(200, ticketListResponse())
          ..gate = Completer<void>();
        final container = await signedInContainer(adapter);

        final loading = container
            .read(eticketListControllerProvider.notifier)
            .load();
        await Future<void>.delayed(Duration.zero);
        await signOut(container);

        adapter.gate!.complete();
        await loading;

        expect(
          container.read(eticketListControllerProvider),
          isA<EticketListLoading>(),
        );
      },
    );

    test(
      'respons lambat order aktif tidak menghidupkan kembali datanya',
      () async {
        final adapter = FakeHttpAdapter.queue([
          FakeResponse(200, activeOrderResponse()),
          FakeResponse(200, orderDetailResponse()),
        ])..gate = Completer<void>();
        final container = await signedInContainer(adapter);

        final loading = container
            .read(orderActiveControllerProvider.notifier)
            .load();
        await Future<void>.delayed(Duration.zero);
        await signOut(container);

        adapter.gate!.complete();
        await loading;

        expect(
          container.read(orderActiveControllerProvider),
          isA<ActiveOrderLoading>(),
        );
      },
    );
  });

  group('Alur widget Sign in A → logout → Sign in B', () {
    testWidgets('tab Tiket & Riwayat langsung loading setelah sesi berakhir, '
        'lalu menampilkan data B tanpa data A', (tester) async {
      final adapter = FakeHttpAdapter.queue([
        // Katalog saat aplikasi dibuka sebagai A.
        FakeResponse(
          200,
          catalogEventsResponse([catalogEventJson(posterUrl: null)]),
        ),
        FakeResponse(200, catalogStatsResponse()),
        // Tab Tiket A.
        FakeResponse(
          200,
          ticketListResponse([
            eticketSummaryJson(
              ticketCode: 'TKT-AKUN-A-00000000000001',
              eventName: 'Festival Akun A',
              ownerName: 'Nama Akun A',
            ),
          ]),
        ),
        // Tab Riwayat A.
        FakeResponse(
          200,
          historyListResponse([
            historyOrderSummaryJson(
              orderCode: 'ORD-AKUN-A-00000001',
              eventName: 'Festival Akun A',
            ),
          ]),
        ),
        // Tab Profil A.
        FakeResponse(
          200,
          profileResponse(
            profileJson(displayName: 'Andi Akun A', phone: '08111111111'),
          ),
        ),
        // Logout.
        FakeResponse(200, {'message': 'Logout berhasil'}),
        // Sign in B (request + verify OTP).
        FakeResponse(200, {'message': 'OTP dikirim'}),
        FakeResponse(200, {
          'success': true,
          'message': 'Autentikasi berhasil',
          'data': {
            'tokens': {
              'access_token': 'access-B',
              'refresh_token': 'refresh-B',
            },
          },
        }),
        // Katalog B (publik — sama untuk semua Akun).
        FakeResponse(
          200,
          catalogEventsResponse([catalogEventJson(posterUrl: null)]),
        ),
        FakeResponse(200, catalogStatsResponse()),
        // Tiket B.
        FakeResponse(
          200,
          ticketListResponse([
            eticketSummaryJson(
              ticketCode: 'TKT-AKUN-B-00000000000002',
              eventName: 'Festival Akun B',
              ownerName: 'Nama Akun B',
            ),
          ]),
        ),
        // Riwayat B.
        FakeResponse(
          200,
          historyListResponse([
            historyOrderSummaryJson(
              orderCode: 'ORD-AKUN-B-00000002',
              eventName: 'Festival Akun B',
            ),
          ]),
        ),
      ]);
      final store = MemoryTokenStore(
        accessToken: 'access-A',
        refreshToken: 'refresh-A',
      );

      final container = await pumpAfterglowApp(
        tester,
        adapter: adapter,
        tokenStore: store,
      );
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();

      // A memuat tiket & riwayat.
      await tester.tap(find.text('Tiket'));
      await tester.pumpAndSettle();
      expect(find.text('Festival Akun A'), findsOneWidget);
      expect(find.text('Nama Akun A'), findsOneWidget);

      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('historyOrderCard_ORD-AKUN-A-00000001')),
        findsOneWidget,
      );

      // A logout lewat tab Profil.
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Andi Akun A'), findsOneWidget);
      // Redesign-07 menambah section tema di bawah bahasa — tombol
      // Keluar di luar viewport awal, gulir dulu sampai ter-build.
      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('signInSubmitButton')), findsOneWidget);

      // Provider per-Akun langsung kosong setelah sesi berakhir — belum
      // ada frame data A terhadap sesi B.
      expect(
        container.read(eticketListControllerProvider),
        isA<EticketListLoading>(),
      );
      expect(
        container.read(historyListControllerProvider),
        isA<HistoryListLoading>(),
      );
      expect(container.read(profileControllerProvider), isA<ProfileLoading>());

      // Sign in sebagai B.
      await tester.enterText(
        find.byKey(const Key('signInEmailField')),
        'bimo@soundtix.id',
      );
      await tester.tap(find.byKey(const Key('signInSubmitButton')));
      await tester.pumpAndSettle();
      await enterOtpCode(tester, '123456');

      // Tab Tiket menampilkan data B — data A tidak pernah tampil.
      await tester.tap(find.text('Tiket'));
      await tester.pumpAndSettle();
      expect(find.text('Festival Akun B'), findsOneWidget);
      expect(find.text('Nama Akun B'), findsOneWidget);
      expect(find.text('Festival Akun A'), findsNothing);
      expect(find.text('Nama Akun A'), findsNothing);
      expect(find.text('TKT-AKUN-A-00000000000001'), findsNothing);

      // Tab Riwayat menampilkan data B — data A tidak pernah tampil.
      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('historyOrderCard_ORD-AKUN-B-00000002')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('historyOrderCard_ORD-AKUN-A-00000001')),
        findsNothing,
      );
    });

    testWidgets(
      'sesi berakhir saat tab tetap terbuka: tab langsung spinner, bukan data A',
      (tester) async {
        final adapter = FakeHttpAdapter.queue([
          FakeResponse(
            200,
            catalogEventsResponse([catalogEventJson(posterUrl: null)]),
          ),
          FakeResponse(200, catalogStatsResponse()),
          FakeResponse(
            200,
            ticketListResponse([
              eticketSummaryJson(
                ticketCode: 'TKT-AKUN-A-00000000000001',
                eventName: 'Festival Akun A',
                ownerName: 'Nama Akun A',
              ),
            ]),
          ),
        ]);
        final store = MemoryTokenStore(
          accessToken: 'access-A',
          refreshToken: 'refresh-A',
        );

        final container = await pumpAfterglowApp(
          tester,
          adapter: adapter,
          tokenStore: store,
        );
        await tester.pump(const Duration(milliseconds: 1200));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tiket'));
        await tester.pumpAndSettle();
        expect(find.text('Festival Akun A'), findsOneWidget);

        // Sesi berakhir dengan tab Tiket tetap terbuka (mis. token dicabut):
        // layar yang terpasang harus langsung kosong.
        await container
            .read(sessionControllerProvider.notifier)
            .markSignedOut();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final ticketTab = find.byType(TicketListScreen);
        expect(
          find.descendant(
            of: ticketTab,
            matching: find.text('Festival Akun A'),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: ticketTab,
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
