// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Afterglow';

  @override
  String get navCatalog => 'Katalog';

  @override
  String get navTickets => 'Tiket';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navProfile => 'Profil';

  @override
  String get placeholderComingSoon =>
      'Modul ini akan hadir setelah fondasi dan modul sebelumnya selesai.';

  @override
  String get errorNetwork =>
      'Server tidak terjangkau. Pastikan backend berjalan.';

  @override
  String get errorTimeout => 'Koneksi habis waktu. Silakan coba lagi.';

  @override
  String get errorServer => 'Server sedang bermasalah. Coba lagi nanti.';

  @override
  String get errorRequest => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String get changeLanguage => 'Ganti bahasa';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get signInEyebrow => 'Akses gerbang // passwordless';

  @override
  String get signInHeadline => 'Masuk Arena Konser';

  @override
  String get signInSubtitle =>
      'Masuk dengan email — kode verifikasi akan dikirim ke email kamu. Nama tampilan boleh dikosongkan.';

  @override
  String get signInEmailLabel => 'Email';

  @override
  String get signInEmailInvalid => 'Format email tidak valid.';

  @override
  String get signInDisplayNameLabel => 'Nama tampilan';

  @override
  String get signInDisplayNameHint => 'Opsional';

  @override
  String get signInSubmit => 'Masuk';

  @override
  String get signInSubmitting => 'Mengirim kode…';

  @override
  String get signInDemoAccounts => 'Akun demo';

  @override
  String get otpTitle => 'Verifikasi OTP';

  @override
  String get otpSentToEyebrow => 'Kode terkirim ke:';

  @override
  String get otpChangeEmail => 'Ganti Email';

  @override
  String get otpFieldLabel => 'Kode OTP';

  @override
  String get otpVerify => 'Verifikasi';

  @override
  String get otpVerifying => 'Memverifikasi…';

  @override
  String otpResendCountdown(int seconds) {
    return 'KIRIM ULANG ${seconds}s';
  }

  @override
  String get otpResendReady => 'KIRIM ULANG';

  @override
  String get otpResending => 'MENGIRIM ULANG…';

  @override
  String otpResent(String email) {
    return 'Kode OTP dikirim ulang ke $email.';
  }

  @override
  String get otpWrongCode => 'Kode OTP salah atau kedaluwarsa. Coba lagi.';

  @override
  String get otpTooManyAttempts =>
      'Terlalu banyak percobaan kode. Minta kode baru lalu coba lagi.';

  @override
  String get otpMissingDraft =>
      'Sesi verifikasi tidak ditemukan. Ulangi dari halaman Sign in.';

  @override
  String get profileNameLabel => 'Nama tampilan';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profilePhoneLabel => 'Nomor HP';

  @override
  String get profilePhoneEmpty => 'Belum diisi';

  @override
  String get profileNameEmpty => 'Belum diisi';

  @override
  String get profileNameInvalid => 'Nama minimal 3 karakter.';

  @override
  String get profileNameTooLong => 'Nama maksimal 50 karakter.';

  @override
  String get profilePhoneInvalid => 'Nomor HP 9–16 digit, boleh diawali +.';

  @override
  String get profileEdit => 'Edit profil';

  @override
  String get profileSave => 'Simpan';

  @override
  String get profileSaving => 'Menyimpan…';

  @override
  String get profileCancel => 'Batal';

  @override
  String get profileSaved => 'Profil tersimpan.';

  @override
  String get profileRetry => 'Coba lagi';

  @override
  String get profileLogout => 'Keluar';

  @override
  String get profileLoggingOut => 'Keluar…';

  @override
  String get profileTheme => 'Tema';

  @override
  String get profileThemeSystem => 'Sistem';

  @override
  String get profileThemeLight => 'Terang';

  @override
  String get profileThemeDark => 'Gelap';

  @override
  String get placeholderEyebrow => 'Informasi // Tidak tersedia';

  @override
  String get bookmarksEmptyEyebrow => 'Event tersimpan // Kosong';

  @override
  String get catalogSearchHint => 'Cari konser, artis, atau kota';

  @override
  String get catalogClearSearch => 'Hapus pencarian';

  @override
  String get catalogFilter => 'Filter';

  @override
  String get catalogFilterTitle => 'Filter katalog';

  @override
  String get catalogFilterCity => 'Kota';

  @override
  String get catalogFilterCityHint => 'Mis. Jakarta';

  @override
  String get catalogFilterGenre => 'Genre';

  @override
  String get catalogSort => 'Urutkan';

  @override
  String get catalogSortNearest => 'Terdekat';

  @override
  String get catalogSortNewest => 'Terbaru';

  @override
  String get catalogSortCheapest => 'Termurah';

  @override
  String get catalogApplyFilters => 'Terapkan';

  @override
  String get catalogResetFilters => 'Reset';

  @override
  String get catalogEmptyTitle => 'Belum ada konser';

  @override
  String get catalogEmptyBody =>
      'Tidak ada event yang cocok dengan pencarian atau filter kamu.';

  @override
  String get catalogEmptyAction => 'Hapus pencarian & filter';

  @override
  String get catalogRetry => 'Coba lagi';

  @override
  String get catalogHeaderEyebrow => 'Katalog resmi // Jadwal tur';

  @override
  String get catalogHeaderTitle => 'Jadwal & Tiket Konser';

  @override
  String get catalogHeroEyebrow => 'Katalog resmi // Jadwal tur';

  @override
  String get catalogHeroTitle => 'Jadwal & Tiket Konser';

  @override
  String get catalogHeroDescription =>
      'Jelajahi jadwal tur terbaru dan amankan tiket resminya langsung dari sini.';

  @override
  String get catalogStatsShowsLive => 'SHOWS LIVE';

  @override
  String get catalogPriceFromLabel => 'Mulai dari';

  @override
  String get catalogGenreAll => 'Semua Genre';

  @override
  String get catalogStatsTitle => 'Statistik platform';

  @override
  String get catalogStatEvents => 'Event aktif';

  @override
  String get catalogStatTickets => 'Tiket terjual';

  @override
  String get catalogStatOrganizers => 'Promotor terverifikasi';

  @override
  String get catalogStatCities => 'Kota';

  @override
  String get catalogDateTba => 'Jadwal menyusul';

  @override
  String get catalogVenueUnknown => 'Venue menyusul';

  @override
  String catalogPriceFrom(String price) {
    return 'Mulai $price';
  }

  @override
  String get catalogPriceUnavailable => 'Harga belum tersedia';

  @override
  String get catalogSoldOut => 'Tiket habis';

  @override
  String get catalogBuyTickets => 'Beli Tiket';

  @override
  String get eventDetailTitle => 'Detail event';

  @override
  String get eventDetailRetry => 'Coba lagi';

  @override
  String get eventDetailAbout => 'Tentang event';

  @override
  String get eventDetailAboutEmpty => 'Deskripsi belum tersedia.';

  @override
  String get eventDetailDate => 'Tanggal';

  @override
  String eventDetailDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get eventDetailVenue => 'Venue';

  @override
  String eventDetailVenueCity(String venue, String city) {
    return '$venue, $city';
  }

  @override
  String get eventDetailEyebrow => 'Konser musik live // Resmi';

  @override
  String eventDetailOccupancy(int percent) {
    return 'OKUPANSI $percent%';
  }

  @override
  String get eventDetailTabLineup => 'Line-up';

  @override
  String get eventDetailTabTerms => 'Syarat & Fasilitas';

  @override
  String get eventDetailTabLocation => 'Lokasi';

  @override
  String get eventDetailNotListed => 'Belum dicantumkan promotor.';

  @override
  String get eventDetailRundown => 'Rundown';

  @override
  String get eventDetailFacilities => 'Fasilitas';

  @override
  String get eventDetailRules => 'Syarat & ketentuan';

  @override
  String get eventDetailRouteMaps => 'Rute Google Maps';

  @override
  String get eventDetailRouteFailed => 'Tidak dapat membuka Maps.';

  @override
  String get eventDetailCategories => 'Kategori tiket';

  @override
  String get eventDetailCategoriesEmpty => 'Kategori tiket belum tersedia.';

  @override
  String eventDetailRemaining(int count) {
    return '$count tiket tersisa';
  }

  @override
  String get eventDetailCategorySoldOut => 'Habis';

  @override
  String get eventDetailOrganizer => 'Penyelenggara';

  @override
  String get eventDetailOrganizerVerified => 'Promotor terverifikasi';

  @override
  String get eventDetailOrganizerUnknown => 'Penyelenggara belum diketahui';

  @override
  String get eventDetailContinue => 'Beli Tiket';

  @override
  String get checkoutTitle => 'Pemesanan';

  @override
  String get checkoutEyebrow => 'Reservasi tiket';

  @override
  String get checkoutRetry => 'Coba lagi';

  @override
  String get checkoutVoucherLabel => 'Kode voucher';

  @override
  String get checkoutVoucherHint => 'Mis. SOUNDTIXUKK';

  @override
  String get checkoutVoucherApply => 'Terapkan';

  @override
  String checkoutVoucherApplied(String code) {
    return 'Voucher $code diterapkan';
  }

  @override
  String get checkoutVoucherRemove => 'Hapus voucher';

  @override
  String get checkoutSummary => 'Ringkasan pesanan';

  @override
  String get checkoutSubtotal => 'Subtotal';

  @override
  String get checkoutDiscount => 'Potongan voucher';

  @override
  String get checkoutPlatformFee => 'Biaya layanan (5%)';

  @override
  String get checkoutTotal => 'Total bayar';

  @override
  String get checkoutPlaceOrder => 'Beli Tiket';

  @override
  String get checkoutPlacing => 'Memproses checkout…';

  @override
  String get checkoutSelectFirst => 'Pilih tiket terlebih dulu.';

  @override
  String get checkoutSuccessTitle => 'Pesanan dibuat';

  @override
  String checkoutSuccessBody(String deadline) {
    return 'Pesanan kamu tercatat resmi. Selesaikan pembayaran sebelum $deadline.';
  }

  @override
  String get checkoutSuccessNoDeadline => 'Pesanan kamu tercatat resmi.';

  @override
  String get checkoutSuccessOrderCode => 'Kode order';

  @override
  String get checkoutStatusPending => 'Menunggu pembayaran';

  @override
  String get amountUnknown => '—';

  @override
  String get checkoutSuccessContinuePay => 'Lanjut Bayar';

  @override
  String get checkoutSuccessViewTicket => 'Lihat Tiket';

  @override
  String get checkoutSuccessBack => 'Kembali ke katalog';

  @override
  String get bookmarksTitle => 'Event tersimpan';

  @override
  String get bookmarksEmptyTitle => 'Belum ada event tersimpan';

  @override
  String get bookmarksEmptyBody =>
      'Ketuk ikon bookmark di detail event untuk menyimpannya di sini.';

  @override
  String get bookmarksExplore => 'Jelajahi katalog';

  @override
  String get bookmarksRetry => 'Coba lagi';

  @override
  String get bookmarksRemove => 'Hapus bookmark';

  @override
  String get bookmarkRemoved => 'Event dihapus dari bookmark.';

  @override
  String get bookmarkSaved => 'Event disimpan ke bookmark.';

  @override
  String get eventDetailBookmarkSave => 'Simpan ke bookmark';

  @override
  String get eventDetailBookmarkRemove => 'Hapus dari bookmark';

  @override
  String get orderActiveTitle => 'Pesanan aktif';

  @override
  String get orderActiveBannerEyebrow => 'Reservasi kuota aktif';

  @override
  String get orderActiveRemainingLabel => 'Sisa waktu bayar';

  @override
  String get orderActiveRefresh => 'Segarkan status';

  @override
  String get orderActiveRetry => 'Coba lagi';

  @override
  String get orderActiveEmpty =>
      'Belum ada pesanan aktif. Checkout dari katalog untuk membuat pesanan.';

  @override
  String get orderActiveCancelled =>
      'Pesanan dibatalkan. Kuota telah dikembalikan.';

  @override
  String get orderActiveBrowseCatalog => 'Jelajahi katalog';

  @override
  String get orderActiveStatusPending => 'Menunggu pembayaran';

  @override
  String get orderActiveStatusPaid => 'Lunas — tiket telah terbit';

  @override
  String get orderActiveStatusUnknown => 'Status tidak diketahui';

  @override
  String orderActiveDeadline(String deadline) {
    return 'Batas pembayaran $deadline';
  }

  @override
  String get orderActiveItems => 'Rincian tiket';

  @override
  String get orderActivePay => 'Lanjut Bayar';

  @override
  String get orderActivePaying => 'Memproses pembayaran…';

  @override
  String get orderActiveCancel => 'Batalkan';

  @override
  String get orderActiveCancelling => 'Membatalkan…';

  @override
  String get orderActiveCancelTitle => 'Batalkan pesanan?';

  @override
  String get orderActiveCancelBody =>
      'Kuota tiket dan voucher akan dikembalikan. Pesanan tidak dapat dipulihkan.';

  @override
  String get orderActiveCancelYes => 'Batalkan';

  @override
  String get orderActiveCancelNo => 'Kembali';

  @override
  String get orderActivePaidHint =>
      'Pesanan lunas. Tiket telah diterbitkan dan kuitansi tersedia.';

  @override
  String get orderActiveReceipt => 'Lihat kuitansi';

  @override
  String get orderActiveReceiptLoading => 'Memuat kuitansi…';

  @override
  String get orderActiveReceiptTitle => 'Kuitansi pembayaran';

  @override
  String get orderActiveStatusExpired => 'Kedaluwarsa';

  @override
  String get orderActiveStatusRefunded => 'Dana dikembalikan';

  @override
  String get orderActiveExpiredHint =>
      'Waktu pembayaran habis. Kuota tiket telah dilepas.';

  @override
  String get orderActiveRefundedHint =>
      'Pembayaran diterima setelah batas waktu habis. Dana akan dikembalikan.';

  @override
  String get orderActivePayLaunchFailed =>
      'Gagal membuka halaman pembayaran. Periksa koneksi dan coba lagi.';

  @override
  String get ticketsTitle => 'Tiket saya';

  @override
  String get ticketsRetry => 'Coba lagi';

  @override
  String get ticketsEmptyTitle => 'Belum ada tiket';

  @override
  String get ticketsEmptyBody =>
      'Tiket kamu akan muncul di sini setelah pembayaran berhasil.';

  @override
  String get ticketsExplore => 'Jelajahi katalog';

  @override
  String get ticketsStatusActive => 'Aktif';

  @override
  String get ticketsStatusUsed => 'Sudah dipakai';

  @override
  String get ticketsStatusCancelled => 'Dibatalkan';

  @override
  String get ticketsStatusRefunded => 'Dana kembali';

  @override
  String get ticketsStatusUnknown => 'Status tidak diketahui';

  @override
  String get ticketsTabReady => 'Siap Masuk';

  @override
  String get ticketsTabUsed => 'Sudah Dipindai';

  @override
  String get ticketsTabCancelled => 'Dibatalkan';

  @override
  String get ticketsShowQr => 'Tampilkan QR';

  @override
  String get ticketsEmptyEyebrow => 'Dompet digital';

  @override
  String get ticketsEmptyReadyTitle => 'Belum ada tiket siap masuk';

  @override
  String get ticketsEmptyReadyBody =>
      'Tiket aktif kamu akan muncul di sini setelah pembayaran berhasil.';

  @override
  String get ticketsEmptyUsedTitle => 'Belum ada tiket dipindai';

  @override
  String get ticketsEmptyUsedBody =>
      'Tiket yang sudah dipindai di gerbang akan muncul di sini.';

  @override
  String get ticketsEmptyCancelledTitle => 'Tidak ada tiket dibatalkan';

  @override
  String get ticketsEmptyCancelledBody =>
      'Tiket yang dibatalkan atau dananya kembali akan muncul di sini.';

  @override
  String get ticketDetailTitle => 'Detail tiket';

  @override
  String get ticketDetailEyebrow => 'Pass resmi // e-tiket';

  @override
  String get ticketDetailRetry => 'Coba lagi';

  @override
  String get ticketDetailOwner => 'Pemegang';

  @override
  String get ticketDetailCode => 'Kode tiket';

  @override
  String get ticketDetailStatus => 'Status';

  @override
  String get ticketDetailUsedAt => 'Dipakai pada';

  @override
  String get ticketDetailQrHint => 'Tunjukkan QR ini di gerbang konser.';

  @override
  String get ticketDetailExpandQr => 'Perbesar QR';

  @override
  String get ticketDetailQrFullscreenTitle => 'QR tiket';

  @override
  String get ticketDetailTransfer => 'Ubah pemegang';

  @override
  String get ticketDetailTransferTitle => 'Ubah nama pemegang tiket';

  @override
  String get ticketDetailTransferLabel => 'Nama pemegang baru';

  @override
  String get ticketDetailTransferHint => 'Mis. Ahmad Dahlan';

  @override
  String get ticketDetailTransferSubmit => 'Simpan';

  @override
  String get ticketDetailTransferSubmitting => 'Menyimpan…';

  @override
  String get ticketDetailTransferInvalid => 'Nama pemegang minimal 2 karakter.';

  @override
  String get ticketDetailTransferTooLong =>
      'Nama pemegang maksimal 100 karakter.';

  @override
  String get ticketDetailTransferSuccess => 'Pemegang tiket diperbarui.';

  @override
  String get ticketDetailTransferDisabledHint =>
      'Tiket yang sudah dipakai/dibatalkan tidak dapat dialihkan.';

  @override
  String get ticketDetailUsedHint =>
      'Tiket ini sudah terpakai sehingga tidak dapat dialihkan.';

  @override
  String get ticketDetailQrPayloadLabel => 'QR payload';

  @override
  String get historyTitle => 'Riwayat pesanan';

  @override
  String get historyEyebrow => 'Hub penonton';

  @override
  String get historyRetry => 'Coba lagi';

  @override
  String get historyRefresh => 'Segarkan riwayat';

  @override
  String get historyEmptyTitle => 'Belum ada pesanan';

  @override
  String get historyEmptyBody =>
      'Pesanan kamu akan muncul di sini setelah checkout.';

  @override
  String get historyBrowseCatalog => 'Jelajahi katalog';

  @override
  String get historyStatusPaid => 'Lunas';

  @override
  String get historyStatusPending => 'Menunggu bayar';

  @override
  String get historyStatusCancelled => 'Dibatalkan';

  @override
  String get historyStatusExpired => 'Kedaluwarsa';

  @override
  String get historyStatusRefunded => 'Dana kembali';

  @override
  String get historyStatusUnknown => 'Status tidak diketahui';

  @override
  String historyItemsSummary(int count) {
    return '$count item';
  }

  @override
  String get historyDetailTitle => 'Detail pesanan';

  @override
  String get historyDetailRetry => 'Coba lagi';

  @override
  String get historyDetailItems => 'Rincian tiket';

  @override
  String historyDetailDeadline(String deadline) {
    return 'Batas pembayaran $deadline';
  }

  @override
  String get historyDetailReceipt => 'Lihat kuitansi';

  @override
  String get historyDetailReceiptReload => 'Muat ulang kuitansi';

  @override
  String get historyDetailReceiptLoading => 'Memuat kuitansi…';

  @override
  String get historyDetailReceiptTitle => 'Kuitansi pembayaran';

  @override
  String get historyDetailReceiptShare => 'Bagikan kuitansi';

  @override
  String get historyDetailReceiptCopied =>
      'Ringkasan kuitansi disalin ke papan klip.';

  @override
  String historyDetailPaymentMethod(String method, String channel) {
    return '$method • $channel';
  }

  @override
  String get historyDetailResend => 'Kirim ulang e-tiket ke email';

  @override
  String get historyDetailResending => 'Mengirim ulang…';

  @override
  String get historyDetailResendTitle => 'Kirim ulang e-tiket?';

  @override
  String get historyDetailResendBody =>
      'E-tiket dan kuitansi akan dikirim ulang ke email kamu.';

  @override
  String get historyDetailResendYes => 'Kirim ulang';

  @override
  String get historyDetailResendNo => 'Batal';

  @override
  String get historyDetailResendSuccess =>
      'E-tiket berhasil dikirim ulang ke email kamu.';

  @override
  String get refundTitle => 'Status refund';

  @override
  String get refundRefresh => 'Segarkan refund';

  @override
  String get refundRetry => 'Coba lagi';

  @override
  String get refundEmptyTitle => 'Belum ada refund';

  @override
  String get refundEmptyBody =>
      'Refund muncul di sini saat event dibatalkan organizer.';

  @override
  String get refundStatusPending => 'Menunggu diproses';

  @override
  String get refundStatusCompleted => 'Selesai';

  @override
  String get refundStatusUnknown => 'Status tidak diketahui';

  @override
  String get refundAmountLabel => 'Dana dikembalikan';

  @override
  String get refundOrderLabel => 'Pesanan';

  @override
  String refundRequestedAt(String date) {
    return 'Diajukan $date';
  }

  @override
  String refundProcessedAt(String date) {
    return 'Selesai $date';
  }
}
