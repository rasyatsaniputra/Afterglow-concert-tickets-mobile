import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/otp_verification_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/catalog/presentation/bookmark_list_screen.dart';
import '../../features/catalog/presentation/catalog_screen.dart';
import '../../features/catalog/presentation/event_detail_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/checkout/presentation/checkout_success_screen.dart';
import '../../features/e_ticket/presentation/ticket_detail_screen.dart';
import '../../features/e_ticket/presentation/ticket_list_screen.dart';
import '../../features/history/presentation/history_detail_screen.dart';
import '../../features/history/presentation/history_list_screen.dart';
import '../../features/history/presentation/refund_list_screen.dart';
import '../../features/order_active/presentation/order_active_screen.dart';
import '../l10n/generated/app_localizations.dart';
import '../presentation/placeholder_screen.dart';
import '../presentation/splash_screen.dart';
import 'app_routes.dart';

/// Routing declarative (go_router) dengan shell untuk bottom navigation
/// (keputusan R1 bagian 01). Alur dalam (Sign in → checkout → bayar → e-tiket)
/// ditambahkan per modul.
///
/// Tab saat ini 4 (Katalog/Tiket/Riwayat/Profil); layar Sign in berada di
/// luar shell.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      // Satu alur Sign in di luar shell bottom-nav: form email + nama
      // opsional, lalu verifikasi OTP dengan SignInChallenge sebagai `extra`.
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.signInVerify,
        builder: (context, state) => const OtpVerificationScreen(),
      ),
      // Pemesanan (tiket 09): pilih tiket per kategori, voucher, dan
      // checkout; suksesnya dibawa sebagai argumen `extra`.
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) =>
            CheckoutScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.checkoutSuccess,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is CheckoutSuccessArgs) {
            return CheckoutSuccessScreen(args: extra);
          }
          final l10n = AppLocalizations.of(context)!;
          return PlaceholderScreen(title: l10n.checkoutTitle);
        },
      ),
      // Order aktif (tiket 10) — di luar shell, dibuka dari sukses checkout.
      GoRoute(
        path: AppRoutes.orderActive,
        builder: (context, state) => const OrderActiveScreen(),
      ),
      GoRoute(
        path: '/tickets/detail/:code',
        builder: (context, state) => TicketDetailScreen(
          ticketCode: state.pathParameters['code']!,
          autoOpenTransfer: state.uri.queryParameters['transfer'] == '1',
        ),
      ),
      // Riwayat (tiket 13) — detail order lama + kuitansi + resend e-tiket
      GoRoute(
        path: AppRoutes.historyDetail,
        builder: (context, state) =>
            HistoryDetailScreen(orderCode: state.pathParameters['code']!),
      ),
      // Refund (tiket 14) — status dana untuk event yang dibatalkan.
      GoRoute(
        path: AppRoutes.refunds,
        builder: (context, state) => const RefundListScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _ShellScaffold(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.catalog,
              builder: (context, state) => const CatalogScreen(),
              routes: [
                GoRoute(
                  path: 'event/:id',
                  builder: (context, state) => EventDetailScreen(
                    eventId: state.pathParameters['id']!,
                  ),
                ),
                GoRoute(
                  path: 'bookmarks',
                  builder: (context, state) => const BookmarkListScreen(),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.tickets,
              builder: (context, state) => const TicketListScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.history,
              builder: (context, state) => const HistoryListScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfileScreen(),
            ),
          ]),
        ],
      ),
    ],
  );
});

class _ShellScaffold extends StatelessWidget {
  const _ShellScaffold({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.event_outlined),
            selectedIcon: const Icon(Icons.event),
            label: l10n.navCatalog,
          ),
          NavigationDestination(
            icon: const Icon(Icons.confirmation_number_outlined),
            selectedIcon: const Icon(Icons.confirmation_number),
            label: l10n.navTickets,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: l10n.navHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
        onDestinationSelected: (index) => shell.goBranch(
          index,
          initialLocation: index == shell.currentIndex,
        ),
      ),
    );
  }
}
