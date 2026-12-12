/// Path route terpusat — dipakai router dan layar agar literal path tidak
/// tersebar dan mudah dilacak.
abstract final class AppRoutes {
  static const splash = '/';
  static const catalog = '/catalog';
  static const tickets = '/tickets';
  static const history = '/history';
  static const profile = '/profile';

  /// Satu alur Sign in, di luar shell bottom-nav.
  static const signIn = '/sign-in';
  static const signInVerify = '/sign-in/verify';

  /// Pemesanan (tiket 09) — tujuan tombol "lanjut" di detail event.
  static const checkout = '/checkout/:id';

  /// Ringkasan pesanan sukses (tiket 09) — di luar shell bottom-nav.
  /// Sengaja bukan `/checkout/sukses` agar tidak tertangkap `:id`.
  static const checkoutSuccess = '/checkout-sukses';

  /// Detail event (tiket 07) — anak dari tab katalog.
  static String eventDetailPath(String id) =>
      '/catalog/event/${Uri.encodeComponent(id)}';

  /// Daftar bookmark (tiket 08) — anak dari tab katalog.
  static const bookmarks = '/catalog/bookmarks';

  static const orderActive = '/order-aktif';

  static const ticketDetail = '/tickets/detail';
  static const historyDetail = '/history/detail/:code';

  /// Daftar status refund (tiket 14) — dibuka dari tab riwayat.
  static const refunds = '/history/refunds';

  static String checkoutPath(String id) =>
      '/checkout/${Uri.encodeComponent(id)}';

  static String ticketDetailPath(String code) =>
      '/tickets/detail/${Uri.encodeComponent(code)}';

  static String historyDetailPath(String code) =>
      '/history/detail/${Uri.encodeComponent(code)}';
}
