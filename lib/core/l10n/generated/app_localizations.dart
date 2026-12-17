import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In id, this message translates to:
  /// **'Afterglow'**
  String get appTitle;

  /// No description provided for @navCatalog.
  ///
  /// In id, this message translates to:
  /// **'Katalog'**
  String get navCatalog;

  /// No description provided for @navTickets.
  ///
  /// In id, this message translates to:
  /// **'Tiket'**
  String get navTickets;

  /// No description provided for @navHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get navHistory;

  /// No description provided for @navProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @placeholderComingSoon.
  ///
  /// In id, this message translates to:
  /// **'Modul ini akan hadir setelah fondasi dan modul sebelumnya selesai.'**
  String get placeholderComingSoon;

  /// No description provided for @errorNetwork.
  ///
  /// In id, this message translates to:
  /// **'Server tidak terjangkau. Pastikan backend berjalan.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In id, this message translates to:
  /// **'Koneksi habis waktu. Silakan coba lagi.'**
  String get errorTimeout;

  /// No description provided for @errorServer.
  ///
  /// In id, this message translates to:
  /// **'Server sedang bermasalah. Coba lagi nanti.'**
  String get errorServer;

  /// No description provided for @errorRequest.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan. Silakan coba lagi.'**
  String get errorRequest;

  /// No description provided for @changeLanguage.
  ///
  /// In id, this message translates to:
  /// **'Ganti bahasa'**
  String get changeLanguage;

  /// No description provided for @languageIndonesian.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @languageEnglish.
  ///
  /// In id, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @signInEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Akses gerbang // passwordless'**
  String get signInEyebrow;

  /// No description provided for @signInHeadline.
  ///
  /// In id, this message translates to:
  /// **'Masuk Arena Konser'**
  String get signInHeadline;

  /// No description provided for @signInSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan email — kode verifikasi akan dikirim ke email kamu. Nama tampilan boleh dikosongkan.'**
  String get signInSubtitle;

  /// No description provided for @signInEmailLabel.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get signInEmailLabel;

  /// No description provided for @signInEmailInvalid.
  ///
  /// In id, this message translates to:
  /// **'Format email tidak valid.'**
  String get signInEmailInvalid;

  /// No description provided for @signInDisplayNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama tampilan'**
  String get signInDisplayNameLabel;

  /// No description provided for @signInDisplayNameHint.
  ///
  /// In id, this message translates to:
  /// **'Opsional'**
  String get signInDisplayNameHint;

  /// No description provided for @signInSubmit.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get signInSubmit;

  /// No description provided for @signInSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Mengirim kode…'**
  String get signInSubmitting;

  /// No description provided for @signInDemoAccounts.
  ///
  /// In id, this message translates to:
  /// **'Akun demo'**
  String get signInDemoAccounts;

  /// No description provided for @otpTitle.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi OTP'**
  String get otpTitle;

  /// No description provided for @otpSentToEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Kode terkirim ke:'**
  String get otpSentToEyebrow;

  /// No description provided for @otpChangeEmail.
  ///
  /// In id, this message translates to:
  /// **'Ganti Email'**
  String get otpChangeEmail;

  /// No description provided for @otpFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode OTP'**
  String get otpFieldLabel;

  /// No description provided for @otpVerify.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi'**
  String get otpVerify;

  /// No description provided for @otpVerifying.
  ///
  /// In id, this message translates to:
  /// **'Memverifikasi…'**
  String get otpVerifying;

  /// No description provided for @otpResendCountdown.
  ///
  /// In id, this message translates to:
  /// **'KIRIM ULANG {seconds}s'**
  String otpResendCountdown(int seconds);

  /// No description provided for @otpResendReady.
  ///
  /// In id, this message translates to:
  /// **'KIRIM ULANG'**
  String get otpResendReady;

  /// No description provided for @otpResending.
  ///
  /// In id, this message translates to:
  /// **'MENGIRIM ULANG…'**
  String get otpResending;

  /// No description provided for @otpResent.
  ///
  /// In id, this message translates to:
  /// **'Kode OTP dikirim ulang ke {email}.'**
  String otpResent(String email);

  /// No description provided for @otpWrongCode.
  ///
  /// In id, this message translates to:
  /// **'Kode OTP salah atau kedaluwarsa. Coba lagi.'**
  String get otpWrongCode;

  /// No description provided for @otpTooManyAttempts.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak percobaan kode. Minta kode baru lalu coba lagi.'**
  String get otpTooManyAttempts;

  /// No description provided for @otpMissingDraft.
  ///
  /// In id, this message translates to:
  /// **'Sesi verifikasi tidak ditemukan. Ulangi dari halaman Sign in.'**
  String get otpMissingDraft;

  /// No description provided for @profileNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama tampilan'**
  String get profileNameLabel;

  /// No description provided for @profileEmailLabel.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get profileEmailLabel;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In id, this message translates to:
  /// **'Nomor HP'**
  String get profilePhoneLabel;

  /// No description provided for @profilePhoneEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum diisi'**
  String get profilePhoneEmpty;

  /// No description provided for @profileNameEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum diisi'**
  String get profileNameEmpty;

  /// No description provided for @profileNameInvalid.
  ///
  /// In id, this message translates to:
  /// **'Nama minimal 3 karakter.'**
  String get profileNameInvalid;

  /// No description provided for @profileNameTooLong.
  ///
  /// In id, this message translates to:
  /// **'Nama maksimal 50 karakter.'**
  String get profileNameTooLong;

  /// No description provided for @profilePhoneInvalid.
  ///
  /// In id, this message translates to:
  /// **'Nomor HP 9–16 digit, boleh diawali +.'**
  String get profilePhoneInvalid;

  /// No description provided for @profileEdit.
  ///
  /// In id, this message translates to:
  /// **'Edit profil'**
  String get profileEdit;

  /// No description provided for @profileSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get profileSave;

  /// No description provided for @profileSaving.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan…'**
  String get profileSaving;

  /// No description provided for @profileCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get profileCancel;

  /// No description provided for @profileSaved.
  ///
  /// In id, this message translates to:
  /// **'Profil tersimpan.'**
  String get profileSaved;

  /// No description provided for @profileRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get profileRetry;

  /// No description provided for @profileLogout.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get profileLogout;

  /// No description provided for @profileLoggingOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar…'**
  String get profileLoggingOut;

  /// No description provided for @profileTheme.
  ///
  /// In id, this message translates to:
  /// **'Tema'**
  String get profileTheme;

  /// No description provided for @profileThemeSystem.
  ///
  /// In id, this message translates to:
  /// **'Sistem'**
  String get profileThemeSystem;

  /// No description provided for @profileThemeLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get profileThemeLight;

  /// No description provided for @profileThemeDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get profileThemeDark;

  /// No description provided for @placeholderEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Informasi // Tidak tersedia'**
  String get placeholderEyebrow;

  /// No description provided for @bookmarksEmptyEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Event tersimpan // Kosong'**
  String get bookmarksEmptyEyebrow;

  /// No description provided for @catalogSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari konser, artis, atau kota'**
  String get catalogSearchHint;

  /// No description provided for @catalogClearSearch.
  ///
  /// In id, this message translates to:
  /// **'Hapus pencarian'**
  String get catalogClearSearch;

  /// No description provided for @catalogFilter.
  ///
  /// In id, this message translates to:
  /// **'Filter'**
  String get catalogFilter;

  /// No description provided for @catalogFilterTitle.
  ///
  /// In id, this message translates to:
  /// **'Filter katalog'**
  String get catalogFilterTitle;

  /// No description provided for @catalogFilterCity.
  ///
  /// In id, this message translates to:
  /// **'Kota'**
  String get catalogFilterCity;

  /// No description provided for @catalogFilterCityHint.
  ///
  /// In id, this message translates to:
  /// **'Mis. Jakarta'**
  String get catalogFilterCityHint;

  /// No description provided for @catalogFilterGenre.
  ///
  /// In id, this message translates to:
  /// **'Genre'**
  String get catalogFilterGenre;

  /// No description provided for @catalogSort.
  ///
  /// In id, this message translates to:
  /// **'Urutkan'**
  String get catalogSort;

  /// No description provided for @catalogSortNearest.
  ///
  /// In id, this message translates to:
  /// **'Terdekat'**
  String get catalogSortNearest;

  /// No description provided for @catalogSortNewest.
  ///
  /// In id, this message translates to:
  /// **'Terbaru'**
  String get catalogSortNewest;

  /// No description provided for @catalogSortCheapest.
  ///
  /// In id, this message translates to:
  /// **'Termurah'**
  String get catalogSortCheapest;

  /// No description provided for @catalogApplyFilters.
  ///
  /// In id, this message translates to:
  /// **'Terapkan'**
  String get catalogApplyFilters;

  /// No description provided for @catalogResetFilters.
  ///
  /// In id, this message translates to:
  /// **'Reset'**
  String get catalogResetFilters;

  /// No description provided for @catalogEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada konser'**
  String get catalogEmptyTitle;

  /// No description provided for @catalogEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada event yang cocok dengan pencarian atau filter kamu.'**
  String get catalogEmptyBody;

  /// No description provided for @catalogEmptyAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus pencarian & filter'**
  String get catalogEmptyAction;

  /// No description provided for @catalogRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get catalogRetry;

  /// No description provided for @catalogHeaderEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Katalog resmi // Jadwal tur'**
  String get catalogHeaderEyebrow;

  /// No description provided for @catalogHeaderTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal & Tiket Konser'**
  String get catalogHeaderTitle;

  /// No description provided for @catalogHeroEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Katalog resmi // Jadwal tur'**
  String get catalogHeroEyebrow;

  /// No description provided for @catalogHeroTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal & Tiket Konser'**
  String get catalogHeroTitle;

  /// No description provided for @catalogHeroDescription.
  ///
  /// In id, this message translates to:
  /// **'Jelajahi jadwal tur terbaru dan amankan tiket resminya langsung dari sini.'**
  String get catalogHeroDescription;

  /// No description provided for @catalogStatsShowsLive.
  ///
  /// In id, this message translates to:
  /// **'SHOWS LIVE'**
  String get catalogStatsShowsLive;

  /// No description provided for @catalogPriceFromLabel.
  ///
  /// In id, this message translates to:
  /// **'Mulai dari'**
  String get catalogPriceFromLabel;

  /// No description provided for @catalogGenreAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Genre'**
  String get catalogGenreAll;

  /// No description provided for @catalogStatsTitle.
  ///
  /// In id, this message translates to:
  /// **'Statistik platform'**
  String get catalogStatsTitle;

  /// No description provided for @catalogStatEvents.
  ///
  /// In id, this message translates to:
  /// **'Event aktif'**
  String get catalogStatEvents;

  /// No description provided for @catalogStatTickets.
  ///
  /// In id, this message translates to:
  /// **'Tiket terjual'**
  String get catalogStatTickets;

  /// No description provided for @catalogStatOrganizers.
  ///
  /// In id, this message translates to:
  /// **'Promotor terverifikasi'**
  String get catalogStatOrganizers;

  /// No description provided for @catalogStatCities.
  ///
  /// In id, this message translates to:
  /// **'Kota'**
  String get catalogStatCities;

  /// No description provided for @catalogDateTba.
  ///
  /// In id, this message translates to:
  /// **'Jadwal menyusul'**
  String get catalogDateTba;

  /// No description provided for @catalogVenueUnknown.
  ///
  /// In id, this message translates to:
  /// **'Venue menyusul'**
  String get catalogVenueUnknown;

  /// No description provided for @catalogPriceFrom.
  ///
  /// In id, this message translates to:
  /// **'Mulai {price}'**
  String catalogPriceFrom(String price);

  /// No description provided for @catalogPriceUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Harga belum tersedia'**
  String get catalogPriceUnavailable;

  /// No description provided for @catalogSoldOut.
  ///
  /// In id, this message translates to:
  /// **'Tiket habis'**
  String get catalogSoldOut;

  /// No description provided for @catalogBuyTickets.
  ///
  /// In id, this message translates to:
  /// **'Beli Tiket'**
  String get catalogBuyTickets;

  /// No description provided for @eventDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail event'**
  String get eventDetailTitle;

  /// No description provided for @eventDetailRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get eventDetailRetry;

  /// No description provided for @eventDetailAbout.
  ///
  /// In id, this message translates to:
  /// **'Tentang event'**
  String get eventDetailAbout;

  /// No description provided for @eventDetailAboutEmpty.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi belum tersedia.'**
  String get eventDetailAboutEmpty;

  /// No description provided for @eventDetailDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get eventDetailDate;

  /// No description provided for @eventDetailDateRange.
  ///
  /// In id, this message translates to:
  /// **'{start} – {end}'**
  String eventDetailDateRange(String start, String end);

  /// No description provided for @eventDetailVenue.
  ///
  /// In id, this message translates to:
  /// **'Venue'**
  String get eventDetailVenue;

  /// No description provided for @eventDetailVenueCity.
  ///
  /// In id, this message translates to:
  /// **'{venue}, {city}'**
  String eventDetailVenueCity(String venue, String city);

  /// No description provided for @eventDetailEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Konser musik live // Resmi'**
  String get eventDetailEyebrow;

  /// No description provided for @eventDetailOccupancy.
  ///
  /// In id, this message translates to:
  /// **'OKUPANSI {percent}%'**
  String eventDetailOccupancy(int percent);

  /// No description provided for @eventDetailTabLineup.
  ///
  /// In id, this message translates to:
  /// **'Line-up'**
  String get eventDetailTabLineup;

  /// No description provided for @eventDetailTabTerms.
  ///
  /// In id, this message translates to:
  /// **'Syarat & Fasilitas'**
  String get eventDetailTabTerms;

  /// No description provided for @eventDetailTabLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi'**
  String get eventDetailTabLocation;

  /// No description provided for @eventDetailNotListed.
  ///
  /// In id, this message translates to:
  /// **'Belum dicantumkan promotor.'**
  String get eventDetailNotListed;

  /// No description provided for @eventDetailRundown.
  ///
  /// In id, this message translates to:
  /// **'Rundown'**
  String get eventDetailRundown;

  /// No description provided for @eventDetailFacilities.
  ///
  /// In id, this message translates to:
  /// **'Fasilitas'**
  String get eventDetailFacilities;

  /// No description provided for @eventDetailRules.
  ///
  /// In id, this message translates to:
  /// **'Syarat & ketentuan'**
  String get eventDetailRules;

  /// No description provided for @eventDetailRouteMaps.
  ///
  /// In id, this message translates to:
  /// **'Rute Google Maps'**
  String get eventDetailRouteMaps;

  /// No description provided for @eventDetailRouteFailed.
  ///
  /// In id, this message translates to:
  /// **'Tidak dapat membuka Maps.'**
  String get eventDetailRouteFailed;

  /// No description provided for @eventDetailCategories.
  ///
  /// In id, this message translates to:
  /// **'Kategori tiket'**
  String get eventDetailCategories;

  /// No description provided for @eventDetailCategoriesEmpty.
  ///
  /// In id, this message translates to:
  /// **'Kategori tiket belum tersedia.'**
  String get eventDetailCategoriesEmpty;

  /// No description provided for @eventDetailRemaining.
  ///
  /// In id, this message translates to:
  /// **'{count} tiket tersisa'**
  String eventDetailRemaining(int count);

  /// No description provided for @eventDetailCategorySoldOut.
  ///
  /// In id, this message translates to:
  /// **'Habis'**
  String get eventDetailCategorySoldOut;

  /// No description provided for @eventDetailOrganizer.
  ///
  /// In id, this message translates to:
  /// **'Penyelenggara'**
  String get eventDetailOrganizer;

  /// No description provided for @eventDetailOrganizerVerified.
  ///
  /// In id, this message translates to:
  /// **'Promotor terverifikasi'**
  String get eventDetailOrganizerVerified;

  /// No description provided for @eventDetailOrganizerUnknown.
  ///
  /// In id, this message translates to:
  /// **'Penyelenggara belum diketahui'**
  String get eventDetailOrganizerUnknown;

  /// No description provided for @eventDetailContinue.
  ///
  /// In id, this message translates to:
  /// **'Beli Tiket'**
  String get eventDetailContinue;

  /// No description provided for @checkoutTitle.
  ///
  /// In id, this message translates to:
  /// **'Pemesanan'**
  String get checkoutTitle;

  /// No description provided for @checkoutEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Reservasi tiket'**
  String get checkoutEyebrow;

  /// No description provided for @checkoutRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get checkoutRetry;

  /// No description provided for @checkoutVoucherLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode voucher'**
  String get checkoutVoucherLabel;

  /// No description provided for @checkoutVoucherHint.
  ///
  /// In id, this message translates to:
  /// **'Mis. SOUNDTIXUKK'**
  String get checkoutVoucherHint;

  /// No description provided for @checkoutVoucherApply.
  ///
  /// In id, this message translates to:
  /// **'Terapkan'**
  String get checkoutVoucherApply;

  /// No description provided for @checkoutVoucherApplied.
  ///
  /// In id, this message translates to:
  /// **'Voucher {code} diterapkan'**
  String checkoutVoucherApplied(String code);

  /// No description provided for @checkoutVoucherRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus voucher'**
  String get checkoutVoucherRemove;

  /// No description provided for @checkoutSummary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan pesanan'**
  String get checkoutSummary;

  /// No description provided for @checkoutSubtotal.
  ///
  /// In id, this message translates to:
  /// **'Subtotal'**
  String get checkoutSubtotal;

  /// No description provided for @checkoutDiscount.
  ///
  /// In id, this message translates to:
  /// **'Potongan voucher'**
  String get checkoutDiscount;

  /// No description provided for @checkoutPlatformFee.
  ///
  /// In id, this message translates to:
  /// **'Biaya layanan (5%)'**
  String get checkoutPlatformFee;

  /// No description provided for @checkoutTotal.
  ///
  /// In id, this message translates to:
  /// **'Total bayar'**
  String get checkoutTotal;

  /// No description provided for @checkoutPlaceOrder.
  ///
  /// In id, this message translates to:
  /// **'Beli Tiket'**
  String get checkoutPlaceOrder;

  /// No description provided for @checkoutPlacing.
  ///
  /// In id, this message translates to:
  /// **'Memproses checkout…'**
  String get checkoutPlacing;

  /// No description provided for @checkoutSelectFirst.
  ///
  /// In id, this message translates to:
  /// **'Pilih tiket terlebih dulu.'**
  String get checkoutSelectFirst;

  /// No description provided for @checkoutSuccessTitle.
  ///
  /// In id, this message translates to:
  /// **'Pesanan dibuat'**
  String get checkoutSuccessTitle;

  /// No description provided for @checkoutSuccessBody.
  ///
  /// In id, this message translates to:
  /// **'Pesanan kamu tercatat resmi. Selesaikan pembayaran sebelum {deadline}.'**
  String checkoutSuccessBody(String deadline);

  /// No description provided for @checkoutSuccessNoDeadline.
  ///
  /// In id, this message translates to:
  /// **'Pesanan kamu tercatat resmi.'**
  String get checkoutSuccessNoDeadline;

  /// No description provided for @checkoutSuccessOrderCode.
  ///
  /// In id, this message translates to:
  /// **'Kode order'**
  String get checkoutSuccessOrderCode;

  /// No description provided for @checkoutStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu pembayaran'**
  String get checkoutStatusPending;

  /// No description provided for @amountUnknown.
  ///
  /// In id, this message translates to:
  /// **'—'**
  String get amountUnknown;

  /// No description provided for @checkoutSuccessContinuePay.
  ///
  /// In id, this message translates to:
  /// **'Lanjut Bayar'**
  String get checkoutSuccessContinuePay;

  /// No description provided for @checkoutSuccessViewTicket.
  ///
  /// In id, this message translates to:
  /// **'Lihat Tiket'**
  String get checkoutSuccessViewTicket;

  /// No description provided for @checkoutSuccessBack.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke katalog'**
  String get checkoutSuccessBack;

  /// No description provided for @bookmarksTitle.
  ///
  /// In id, this message translates to:
  /// **'Event tersimpan'**
  String get bookmarksTitle;

  /// No description provided for @bookmarksEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada event tersimpan'**
  String get bookmarksEmptyTitle;

  /// No description provided for @bookmarksEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Ketuk ikon bookmark di detail event untuk menyimpannya di sini.'**
  String get bookmarksEmptyBody;

  /// No description provided for @bookmarksExplore.
  ///
  /// In id, this message translates to:
  /// **'Jelajahi katalog'**
  String get bookmarksExplore;

  /// No description provided for @bookmarksRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get bookmarksRetry;

  /// No description provided for @bookmarksRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus bookmark'**
  String get bookmarksRemove;

  /// No description provided for @bookmarkRemoved.
  ///
  /// In id, this message translates to:
  /// **'Event dihapus dari bookmark.'**
  String get bookmarkRemoved;

  /// No description provided for @bookmarkSaved.
  ///
  /// In id, this message translates to:
  /// **'Event disimpan ke bookmark.'**
  String get bookmarkSaved;

  /// No description provided for @eventDetailBookmarkSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan ke bookmark'**
  String get eventDetailBookmarkSave;

  /// No description provided for @eventDetailBookmarkRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus dari bookmark'**
  String get eventDetailBookmarkRemove;

  /// No description provided for @orderActiveTitle.
  ///
  /// In id, this message translates to:
  /// **'Pesanan aktif'**
  String get orderActiveTitle;

  /// No description provided for @orderActiveBannerEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Reservasi kuota aktif'**
  String get orderActiveBannerEyebrow;

  /// No description provided for @orderActiveRemainingLabel.
  ///
  /// In id, this message translates to:
  /// **'Sisa waktu bayar'**
  String get orderActiveRemainingLabel;

  /// No description provided for @orderActiveRefresh.
  ///
  /// In id, this message translates to:
  /// **'Segarkan status'**
  String get orderActiveRefresh;

  /// No description provided for @orderActiveRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get orderActiveRetry;

  /// No description provided for @orderActiveEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pesanan aktif. Checkout dari katalog untuk membuat pesanan.'**
  String get orderActiveEmpty;

  /// No description provided for @orderActiveCancelled.
  ///
  /// In id, this message translates to:
  /// **'Pesanan dibatalkan. Kuota telah dikembalikan.'**
  String get orderActiveCancelled;

  /// No description provided for @orderActiveBrowseCatalog.
  ///
  /// In id, this message translates to:
  /// **'Jelajahi katalog'**
  String get orderActiveBrowseCatalog;

  /// No description provided for @orderActiveStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu pembayaran'**
  String get orderActiveStatusPending;

  /// No description provided for @orderActiveStatusPaid.
  ///
  /// In id, this message translates to:
  /// **'Lunas — tiket telah terbit'**
  String get orderActiveStatusPaid;

  /// No description provided for @orderActiveStatusUnknown.
  ///
  /// In id, this message translates to:
  /// **'Status tidak diketahui'**
  String get orderActiveStatusUnknown;

  /// No description provided for @orderActiveDeadline.
  ///
  /// In id, this message translates to:
  /// **'Batas pembayaran {deadline}'**
  String orderActiveDeadline(String deadline);

  /// No description provided for @orderActiveItems.
  ///
  /// In id, this message translates to:
  /// **'Rincian tiket'**
  String get orderActiveItems;

  /// No description provided for @orderActivePay.
  ///
  /// In id, this message translates to:
  /// **'Lanjut Bayar'**
  String get orderActivePay;

  /// No description provided for @orderActivePaying.
  ///
  /// In id, this message translates to:
  /// **'Memproses pembayaran…'**
  String get orderActivePaying;

  /// No description provided for @orderActiveCancel.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get orderActiveCancel;

  /// No description provided for @orderActiveCancelling.
  ///
  /// In id, this message translates to:
  /// **'Membatalkan…'**
  String get orderActiveCancelling;

  /// No description provided for @orderActiveCancelTitle.
  ///
  /// In id, this message translates to:
  /// **'Batalkan pesanan?'**
  String get orderActiveCancelTitle;

  /// No description provided for @orderActiveCancelBody.
  ///
  /// In id, this message translates to:
  /// **'Kuota tiket dan voucher akan dikembalikan. Pesanan tidak dapat dipulihkan.'**
  String get orderActiveCancelBody;

  /// No description provided for @orderActiveCancelYes.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get orderActiveCancelYes;

  /// No description provided for @orderActiveCancelNo.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get orderActiveCancelNo;

  /// No description provided for @orderActivePaidHint.
  ///
  /// In id, this message translates to:
  /// **'Pesanan lunas. Tiket telah diterbitkan dan kuitansi tersedia.'**
  String get orderActivePaidHint;

  /// No description provided for @orderActiveReceipt.
  ///
  /// In id, this message translates to:
  /// **'Lihat kuitansi'**
  String get orderActiveReceipt;

  /// No description provided for @orderActiveReceiptLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat kuitansi…'**
  String get orderActiveReceiptLoading;

  /// No description provided for @orderActiveReceiptTitle.
  ///
  /// In id, this message translates to:
  /// **'Kuitansi pembayaran'**
  String get orderActiveReceiptTitle;

  /// No description provided for @orderActiveStatusExpired.
  ///
  /// In id, this message translates to:
  /// **'Kedaluwarsa'**
  String get orderActiveStatusExpired;

  /// No description provided for @orderActiveStatusRefunded.
  ///
  /// In id, this message translates to:
  /// **'Dana dikembalikan'**
  String get orderActiveStatusRefunded;

  /// No description provided for @orderActiveExpiredHint.
  ///
  /// In id, this message translates to:
  /// **'Waktu pembayaran habis. Kuota tiket telah dilepas.'**
  String get orderActiveExpiredHint;

  /// No description provided for @orderActiveRefundedHint.
  ///
  /// In id, this message translates to:
  /// **'Pembayaran diterima setelah batas waktu habis. Dana akan dikembalikan.'**
  String get orderActiveRefundedHint;

  /// No description provided for @orderActivePayLaunchFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membuka halaman pembayaran. Periksa koneksi dan coba lagi.'**
  String get orderActivePayLaunchFailed;

  /// No description provided for @ticketsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tiket saya'**
  String get ticketsTitle;

  /// No description provided for @ticketsRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get ticketsRetry;

  /// No description provided for @ticketsEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tiket'**
  String get ticketsEmptyTitle;

  /// No description provided for @ticketsEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Tiket kamu akan muncul di sini setelah pembayaran berhasil.'**
  String get ticketsEmptyBody;

  /// No description provided for @ticketsExplore.
  ///
  /// In id, this message translates to:
  /// **'Jelajahi katalog'**
  String get ticketsExplore;

  /// No description provided for @ticketsStatusActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get ticketsStatusActive;

  /// No description provided for @ticketsStatusUsed.
  ///
  /// In id, this message translates to:
  /// **'Sudah dipakai'**
  String get ticketsStatusUsed;

  /// No description provided for @ticketsStatusCancelled.
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get ticketsStatusCancelled;

  /// No description provided for @ticketsStatusRefunded.
  ///
  /// In id, this message translates to:
  /// **'Dana kembali'**
  String get ticketsStatusRefunded;

  /// No description provided for @ticketsStatusUnknown.
  ///
  /// In id, this message translates to:
  /// **'Status tidak diketahui'**
  String get ticketsStatusUnknown;

  /// No description provided for @ticketsTabReady.
  ///
  /// In id, this message translates to:
  /// **'Siap Masuk'**
  String get ticketsTabReady;

  /// No description provided for @ticketsTabUsed.
  ///
  /// In id, this message translates to:
  /// **'Sudah Dipindai'**
  String get ticketsTabUsed;

  /// No description provided for @ticketsTabCancelled.
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get ticketsTabCancelled;

  /// No description provided for @ticketsShowQr.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan QR'**
  String get ticketsShowQr;

  /// No description provided for @ticketsEmptyEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Dompet digital'**
  String get ticketsEmptyEyebrow;

  /// No description provided for @ticketsEmptyReadyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tiket siap masuk'**
  String get ticketsEmptyReadyTitle;

  /// No description provided for @ticketsEmptyReadyBody.
  ///
  /// In id, this message translates to:
  /// **'Tiket aktif kamu akan muncul di sini setelah pembayaran berhasil.'**
  String get ticketsEmptyReadyBody;

  /// No description provided for @ticketsEmptyUsedTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tiket dipindai'**
  String get ticketsEmptyUsedTitle;

  /// No description provided for @ticketsEmptyUsedBody.
  ///
  /// In id, this message translates to:
  /// **'Tiket yang sudah dipindai di gerbang akan muncul di sini.'**
  String get ticketsEmptyUsedBody;

  /// No description provided for @ticketsEmptyCancelledTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tiket dibatalkan'**
  String get ticketsEmptyCancelledTitle;

  /// No description provided for @ticketsEmptyCancelledBody.
  ///
  /// In id, this message translates to:
  /// **'Tiket yang dibatalkan atau dananya kembali akan muncul di sini.'**
  String get ticketsEmptyCancelledBody;

  /// No description provided for @ticketDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail tiket'**
  String get ticketDetailTitle;

  /// No description provided for @ticketDetailEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Pass resmi // e-tiket'**
  String get ticketDetailEyebrow;

  /// No description provided for @ticketDetailRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get ticketDetailRetry;

  /// No description provided for @ticketDetailOwner.
  ///
  /// In id, this message translates to:
  /// **'Pemegang'**
  String get ticketDetailOwner;

  /// No description provided for @ticketDetailCode.
  ///
  /// In id, this message translates to:
  /// **'Kode tiket'**
  String get ticketDetailCode;

  /// No description provided for @ticketDetailStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get ticketDetailStatus;

  /// No description provided for @ticketDetailUsedAt.
  ///
  /// In id, this message translates to:
  /// **'Dipakai pada'**
  String get ticketDetailUsedAt;

  /// No description provided for @ticketDetailQrHint.
  ///
  /// In id, this message translates to:
  /// **'Tunjukkan QR ini di gerbang konser.'**
  String get ticketDetailQrHint;

  /// No description provided for @ticketDetailExpandQr.
  ///
  /// In id, this message translates to:
  /// **'Perbesar QR'**
  String get ticketDetailExpandQr;

  /// No description provided for @ticketDetailQrFullscreenTitle.
  ///
  /// In id, this message translates to:
  /// **'QR tiket'**
  String get ticketDetailQrFullscreenTitle;

  /// No description provided for @ticketDetailTransfer.
  ///
  /// In id, this message translates to:
  /// **'Ubah pemegang'**
  String get ticketDetailTransfer;

  /// No description provided for @ticketDetailTransferTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah nama pemegang tiket'**
  String get ticketDetailTransferTitle;

  /// No description provided for @ticketDetailTransferLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama pemegang baru'**
  String get ticketDetailTransferLabel;

  /// No description provided for @ticketDetailTransferHint.
  ///
  /// In id, this message translates to:
  /// **'Mis. Ahmad Dahlan'**
  String get ticketDetailTransferHint;

  /// No description provided for @ticketDetailTransferSubmit.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get ticketDetailTransferSubmit;

  /// No description provided for @ticketDetailTransferSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan…'**
  String get ticketDetailTransferSubmitting;

  /// No description provided for @ticketDetailTransferInvalid.
  ///
  /// In id, this message translates to:
  /// **'Nama pemegang minimal 2 karakter.'**
  String get ticketDetailTransferInvalid;

  /// No description provided for @ticketDetailTransferTooLong.
  ///
  /// In id, this message translates to:
  /// **'Nama pemegang maksimal 100 karakter.'**
  String get ticketDetailTransferTooLong;

  /// No description provided for @ticketDetailTransferSuccess.
  ///
  /// In id, this message translates to:
  /// **'Pemegang tiket diperbarui.'**
  String get ticketDetailTransferSuccess;

  /// No description provided for @ticketDetailTransferDisabledHint.
  ///
  /// In id, this message translates to:
  /// **'Tiket yang sudah dipakai/dibatalkan tidak dapat dialihkan.'**
  String get ticketDetailTransferDisabledHint;

  /// No description provided for @ticketDetailUsedHint.
  ///
  /// In id, this message translates to:
  /// **'Tiket ini sudah terpakai sehingga tidak dapat dialihkan.'**
  String get ticketDetailUsedHint;

  /// No description provided for @ticketDetailQrPayloadLabel.
  ///
  /// In id, this message translates to:
  /// **'QR payload'**
  String get ticketDetailQrPayloadLabel;

  /// No description provided for @historyTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat pesanan'**
  String get historyTitle;

  /// No description provided for @historyEyebrow.
  ///
  /// In id, this message translates to:
  /// **'Hub penonton'**
  String get historyEyebrow;

  /// No description provided for @historyRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get historyRetry;

  /// No description provided for @historyRefresh.
  ///
  /// In id, this message translates to:
  /// **'Segarkan riwayat'**
  String get historyRefresh;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pesanan'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Pesanan kamu akan muncul di sini setelah checkout.'**
  String get historyEmptyBody;

  /// No description provided for @historyBrowseCatalog.
  ///
  /// In id, this message translates to:
  /// **'Jelajahi katalog'**
  String get historyBrowseCatalog;

  /// No description provided for @historyStatusPaid.
  ///
  /// In id, this message translates to:
  /// **'Lunas'**
  String get historyStatusPaid;

  /// No description provided for @historyStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu bayar'**
  String get historyStatusPending;

  /// No description provided for @historyStatusCancelled.
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get historyStatusCancelled;

  /// No description provided for @historyStatusExpired.
  ///
  /// In id, this message translates to:
  /// **'Kedaluwarsa'**
  String get historyStatusExpired;

  /// No description provided for @historyStatusRefunded.
  ///
  /// In id, this message translates to:
  /// **'Dana kembali'**
  String get historyStatusRefunded;

  /// No description provided for @historyStatusUnknown.
  ///
  /// In id, this message translates to:
  /// **'Status tidak diketahui'**
  String get historyStatusUnknown;

  /// No description provided for @historyItemsSummary.
  ///
  /// In id, this message translates to:
  /// **'{count} item'**
  String historyItemsSummary(int count);

  /// No description provided for @historyDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail pesanan'**
  String get historyDetailTitle;

  /// No description provided for @historyDetailRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get historyDetailRetry;

  /// No description provided for @historyDetailItems.
  ///
  /// In id, this message translates to:
  /// **'Rincian tiket'**
  String get historyDetailItems;

  /// No description provided for @historyDetailDeadline.
  ///
  /// In id, this message translates to:
  /// **'Batas pembayaran {deadline}'**
  String historyDetailDeadline(String deadline);

  /// No description provided for @historyDetailReceipt.
  ///
  /// In id, this message translates to:
  /// **'Lihat kuitansi'**
  String get historyDetailReceipt;

  /// No description provided for @historyDetailReceiptReload.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang kuitansi'**
  String get historyDetailReceiptReload;

  /// No description provided for @historyDetailReceiptLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat kuitansi…'**
  String get historyDetailReceiptLoading;

  /// No description provided for @historyDetailReceiptTitle.
  ///
  /// In id, this message translates to:
  /// **'Kuitansi pembayaran'**
  String get historyDetailReceiptTitle;

  /// No description provided for @historyDetailReceiptShare.
  ///
  /// In id, this message translates to:
  /// **'Bagikan kuitansi'**
  String get historyDetailReceiptShare;

  /// No description provided for @historyDetailReceiptCopied.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan kuitansi disalin ke papan klip.'**
  String get historyDetailReceiptCopied;

  /// No description provided for @historyDetailPaymentMethod.
  ///
  /// In id, this message translates to:
  /// **'{method} • {channel}'**
  String historyDetailPaymentMethod(String method, String channel);

  /// No description provided for @historyDetailResend.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang e-tiket ke email'**
  String get historyDetailResend;

  /// No description provided for @historyDetailResending.
  ///
  /// In id, this message translates to:
  /// **'Mengirim ulang…'**
  String get historyDetailResending;

  /// No description provided for @historyDetailResendTitle.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang e-tiket?'**
  String get historyDetailResendTitle;

  /// No description provided for @historyDetailResendBody.
  ///
  /// In id, this message translates to:
  /// **'E-tiket dan kuitansi akan dikirim ulang ke email kamu.'**
  String get historyDetailResendBody;

  /// No description provided for @historyDetailResendYes.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang'**
  String get historyDetailResendYes;

  /// No description provided for @historyDetailResendNo.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get historyDetailResendNo;

  /// No description provided for @historyDetailResendSuccess.
  ///
  /// In id, this message translates to:
  /// **'E-tiket berhasil dikirim ulang ke email kamu.'**
  String get historyDetailResendSuccess;

  /// No description provided for @refundTitle.
  ///
  /// In id, this message translates to:
  /// **'Status refund'**
  String get refundTitle;

  /// No description provided for @refundRefresh.
  ///
  /// In id, this message translates to:
  /// **'Segarkan refund'**
  String get refundRefresh;

  /// No description provided for @refundRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get refundRetry;

  /// No description provided for @refundEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada refund'**
  String get refundEmptyTitle;

  /// No description provided for @refundEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Refund muncul di sini saat event dibatalkan organizer.'**
  String get refundEmptyBody;

  /// No description provided for @refundStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu diproses'**
  String get refundStatusPending;

  /// No description provided for @refundStatusCompleted.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get refundStatusCompleted;

  /// No description provided for @refundStatusUnknown.
  ///
  /// In id, this message translates to:
  /// **'Status tidak diketahui'**
  String get refundStatusUnknown;

  /// No description provided for @refundAmountLabel.
  ///
  /// In id, this message translates to:
  /// **'Dana dikembalikan'**
  String get refundAmountLabel;

  /// No description provided for @refundOrderLabel.
  ///
  /// In id, this message translates to:
  /// **'Pesanan'**
  String get refundOrderLabel;

  /// No description provided for @refundRequestedAt.
  ///
  /// In id, this message translates to:
  /// **'Diajukan {date}'**
  String refundRequestedAt(String date);

  /// No description provided for @refundProcessedAt.
  ///
  /// In id, this message translates to:
  /// **'Selesai {date}'**
  String refundProcessedAt(String date);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
