// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Afterglow';

  @override
  String get navCatalog => 'Catalog';

  @override
  String get navTickets => 'Tickets';

  @override
  String get navHistory => 'History';

  @override
  String get navProfile => 'Profile';

  @override
  String get placeholderComingSoon =>
      'This module will arrive after the foundation and previous modules are done.';

  @override
  String get errorNetwork =>
      'Server unreachable. Make sure the backend is running.';

  @override
  String get errorTimeout => 'Connection timed out. Please try again.';

  @override
  String get errorServer => 'The server is having problems. Try again later.';

  @override
  String get errorRequest => 'Something went wrong. Please try again.';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get signInEyebrow => 'Gate access // passwordless';

  @override
  String get signInHeadline => 'Enter the Concert Arena';

  @override
  String get signInSubtitle =>
      'Sign in with your email — a verification code will be sent to your inbox. Display name is optional.';

  @override
  String get signInEmailLabel => 'Email';

  @override
  String get signInEmailInvalid => 'Invalid email format.';

  @override
  String get signInDisplayNameLabel => 'Display name';

  @override
  String get signInDisplayNameHint => 'Optional';

  @override
  String get signInSubmit => 'Sign in';

  @override
  String get signInSubmitting => 'Sending code…';

  @override
  String get signInDemoAccounts => 'Demo accounts';

  @override
  String get otpTitle => 'OTP Verification';

  @override
  String get otpSentToEyebrow => 'Code sent to:';

  @override
  String get otpChangeEmail => 'Change Email';

  @override
  String get otpFieldLabel => 'OTP code';

  @override
  String get otpVerify => 'Verify';

  @override
  String get otpVerifying => 'Verifying…';

  @override
  String otpResendCountdown(int seconds) {
    return 'RESEND IN ${seconds}s';
  }

  @override
  String get otpResendReady => 'RESEND';

  @override
  String get otpResending => 'RESENDING…';

  @override
  String otpResent(String email) {
    return 'A new OTP code was sent to $email.';
  }

  @override
  String get otpWrongCode => 'The OTP code is wrong or expired. Try again.';

  @override
  String get otpTooManyAttempts =>
      'Too many code attempts. Request a new code and try again.';

  @override
  String get otpMissingDraft =>
      'Verification session not found. Start again from the sign-in page.';

  @override
  String get profileNameLabel => 'Display name';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profilePhoneLabel => 'Phone number';

  @override
  String get profilePhoneEmpty => 'Not set';

  @override
  String get profileNameEmpty => 'Not set';

  @override
  String get profileNameInvalid => 'Name must be at least 3 characters.';

  @override
  String get profileNameTooLong => 'Name must be at most 50 characters.';

  @override
  String get profilePhoneInvalid =>
      'Phone number must be 9–16 digits and may start with +.';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaving => 'Saving…';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get profileRetry => 'Try again';

  @override
  String get profileLogout => 'Sign out';

  @override
  String get profileLoggingOut => 'Signing out…';

  @override
  String get profileTheme => 'Theme';

  @override
  String get profileThemeSystem => 'System';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get placeholderEyebrow => 'Information // Unavailable';

  @override
  String get bookmarksEmptyEyebrow => 'Saved events // Empty';

  @override
  String get catalogSearchHint => 'Search concerts, artists, or cities';

  @override
  String get catalogClearSearch => 'Clear search';

  @override
  String get catalogFilter => 'Filter';

  @override
  String get catalogFilterTitle => 'Filter catalog';

  @override
  String get catalogFilterCity => 'City';

  @override
  String get catalogFilterCityHint => 'e.g. Jakarta';

  @override
  String get catalogFilterGenre => 'Genre';

  @override
  String get catalogSort => 'Sort by';

  @override
  String get catalogSortNearest => 'Nearest';

  @override
  String get catalogSortNewest => 'Newest';

  @override
  String get catalogSortCheapest => 'Cheapest';

  @override
  String get catalogApplyFilters => 'Apply';

  @override
  String get catalogResetFilters => 'Reset';

  @override
  String get catalogEmptyTitle => 'No concerts yet';

  @override
  String get catalogEmptyBody => 'No events match your search or filters.';

  @override
  String get catalogEmptyAction => 'Clear search & filters';

  @override
  String get catalogRetry => 'Try again';

  @override
  String get catalogHeaderEyebrow => 'Official catalog // Tour schedule';

  @override
  String get catalogHeaderTitle => 'Concert Schedule & Tickets';

  @override
  String get catalogHeroEyebrow => 'Official catalog // Tour schedule';

  @override
  String get catalogHeroTitle => 'Concert Schedule & Tickets';

  @override
  String get catalogHeroDescription =>
      'Browse the latest tour schedule and secure official tickets right here.';

  @override
  String get catalogStatsShowsLive => 'SHOWS LIVE';

  @override
  String get catalogPriceFromLabel => 'From';

  @override
  String get catalogGenreAll => 'All Genres';

  @override
  String get catalogStatsTitle => 'Platform stats';

  @override
  String get catalogStatEvents => 'Active events';

  @override
  String get catalogStatTickets => 'Tickets sold';

  @override
  String get catalogStatOrganizers => 'Verified organizers';

  @override
  String get catalogStatCities => 'Cities';

  @override
  String get catalogDateTba => 'Schedule to be announced';

  @override
  String get catalogVenueUnknown => 'Venue to be announced';

  @override
  String catalogPriceFrom(String price) {
    return 'From $price';
  }

  @override
  String get catalogPriceUnavailable => 'Price unavailable';

  @override
  String get catalogSoldOut => 'Sold out';

  @override
  String get catalogBuyTickets => 'Buy Tickets';

  @override
  String get eventDetailTitle => 'Event details';

  @override
  String get eventDetailRetry => 'Try again';

  @override
  String get eventDetailAbout => 'About the event';

  @override
  String get eventDetailAboutEmpty => 'Description not available yet.';

  @override
  String get eventDetailDate => 'Date';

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
  String get eventDetailEyebrow => 'Live concert // Official';

  @override
  String eventDetailOccupancy(int percent) {
    return 'OCCUPANCY $percent%';
  }

  @override
  String get eventDetailTabLineup => 'Line-up';

  @override
  String get eventDetailTabTerms => 'Terms & Facilities';

  @override
  String get eventDetailTabLocation => 'Location';

  @override
  String get eventDetailNotListed => 'Not yet listed by the promoter.';

  @override
  String get eventDetailRundown => 'Rundown';

  @override
  String get eventDetailFacilities => 'Facilities';

  @override
  String get eventDetailRules => 'Terms & rules';

  @override
  String get eventDetailRouteMaps => 'Google Maps route';

  @override
  String get eventDetailRouteFailed => 'Could not open Maps.';

  @override
  String get eventDetailCategories => 'Ticket categories';

  @override
  String get eventDetailCategoriesEmpty =>
      'Ticket categories not available yet.';

  @override
  String eventDetailRemaining(int count) {
    return '$count tickets left';
  }

  @override
  String get eventDetailCategorySoldOut => 'Sold out';

  @override
  String get eventDetailOrganizer => 'Organizer';

  @override
  String get eventDetailOrganizerVerified => 'Verified organizer';

  @override
  String get eventDetailOrganizerUnknown => 'Organizer unknown';

  @override
  String get eventDetailContinue => 'Buy Tickets';

  @override
  String get checkoutTitle => 'Booking';

  @override
  String get checkoutEyebrow => 'Ticket reservation';

  @override
  String get checkoutRetry => 'Try again';

  @override
  String get checkoutVoucherLabel => 'Voucher code';

  @override
  String get checkoutVoucherHint => 'E.g. SOUNDTIXUKK';

  @override
  String get checkoutVoucherApply => 'Apply';

  @override
  String checkoutVoucherApplied(String code) {
    return 'Voucher $code applied';
  }

  @override
  String get checkoutVoucherRemove => 'Remove voucher';

  @override
  String get checkoutSummary => 'Order summary';

  @override
  String get checkoutSubtotal => 'Subtotal';

  @override
  String get checkoutDiscount => 'Voucher discount';

  @override
  String get checkoutPlatformFee => 'Service fee (5%)';

  @override
  String get checkoutTotal => 'Total to pay';

  @override
  String get checkoutPlaceOrder => 'Buy Tickets';

  @override
  String get checkoutPlacing => 'Processing checkout…';

  @override
  String get checkoutSelectFirst => 'Pick a ticket first.';

  @override
  String get checkoutSuccessTitle => 'Order created';

  @override
  String checkoutSuccessBody(String deadline) {
    return 'Your order is recorded. Complete the payment before $deadline.';
  }

  @override
  String get checkoutSuccessNoDeadline => 'Your order is recorded.';

  @override
  String get checkoutSuccessOrderCode => 'Order code';

  @override
  String get checkoutStatusPending => 'Awaiting payment';

  @override
  String get amountUnknown => '—';

  @override
  String get checkoutSuccessContinuePay => 'Continue to payment';

  @override
  String get checkoutSuccessViewTicket => 'View tickets';

  @override
  String get checkoutSuccessBack => 'Back to catalog';

  @override
  String get bookmarksTitle => 'Saved events';

  @override
  String get bookmarksEmptyTitle => 'No saved events yet';

  @override
  String get bookmarksEmptyBody =>
      'Tap the bookmark icon on an event\'s detail page to save it here.';

  @override
  String get bookmarksExplore => 'Browse catalog';

  @override
  String get bookmarksRetry => 'Try again';

  @override
  String get bookmarksRemove => 'Remove bookmark';

  @override
  String get bookmarkRemoved => 'Event removed from bookmarks.';

  @override
  String get bookmarkSaved => 'Event saved to bookmarks.';

  @override
  String get eventDetailBookmarkSave => 'Save to bookmarks';

  @override
  String get eventDetailBookmarkRemove => 'Remove from bookmarks';

  @override
  String get orderActiveTitle => 'Active order';

  @override
  String get orderActiveBannerEyebrow => 'Quota reservation active';

  @override
  String get orderActiveRemainingLabel => 'Time remaining';

  @override
  String get orderActiveRefresh => 'Refresh status';

  @override
  String get orderActiveRetry => 'Try again';

  @override
  String get orderActiveEmpty =>
      'No active order yet. Checkout from catalog to create an order.';

  @override
  String get orderActiveCancelled =>
      'Order cancelled. Quota has been restored.';

  @override
  String get orderActiveBrowseCatalog => 'Browse catalog';

  @override
  String get orderActiveStatusPending => 'Awaiting payment';

  @override
  String get orderActiveStatusPaid => 'Paid — tickets issued';

  @override
  String get orderActiveStatusUnknown => 'Unknown status';

  @override
  String orderActiveDeadline(String deadline) {
    return 'Payment due $deadline';
  }

  @override
  String get orderActiveItems => 'Ticket details';

  @override
  String get orderActivePay => 'Continue to payment';

  @override
  String get orderActivePaying => 'Processing payment…';

  @override
  String get orderActiveCancel => 'Cancel';

  @override
  String get orderActiveCancelling => 'Cancelling…';

  @override
  String get orderActiveCancelTitle => 'Cancel order?';

  @override
  String get orderActiveCancelBody =>
      'Ticket and voucher quota will be restored. This cannot be undone.';

  @override
  String get orderActiveCancelYes => 'Cancel';

  @override
  String get orderActiveCancelNo => 'Go back';

  @override
  String get orderActivePaidHint =>
      'Order paid. Tickets are issued and receipt is available.';

  @override
  String get orderActiveReceipt => 'View receipt';

  @override
  String get orderActiveReceiptLoading => 'Loading receipt…';

  @override
  String get orderActiveReceiptTitle => 'Payment receipt';

  @override
  String get orderActiveStatusExpired => 'Expired';

  @override
  String get orderActiveStatusRefunded => 'Refunded';

  @override
  String get orderActiveExpiredHint =>
      'Payment time has elapsed. Ticket quota has been released.';

  @override
  String get orderActiveRefundedHint =>
      'Payment was received after the deadline. Your funds will be returned.';

  @override
  String get orderActivePayLaunchFailed =>
      'Failed to open payment page. Check your connection and try again.';

  @override
  String get ticketsTitle => 'My tickets';

  @override
  String get ticketsRetry => 'Try again';

  @override
  String get ticketsEmptyTitle => 'No tickets yet';

  @override
  String get ticketsEmptyBody =>
      'Your tickets will appear here after successful payment.';

  @override
  String get ticketsExplore => 'Browse catalog';

  @override
  String get ticketsStatusActive => 'Active';

  @override
  String get ticketsStatusUsed => 'Used';

  @override
  String get ticketsStatusCancelled => 'Cancelled';

  @override
  String get ticketsStatusRefunded => 'Refunded';

  @override
  String get ticketsStatusUnknown => 'Unknown status';

  @override
  String get ticketsTabReady => 'Ready to Enter';

  @override
  String get ticketsTabUsed => 'Scanned';

  @override
  String get ticketsTabCancelled => 'Cancelled';

  @override
  String get ticketsShowQr => 'Show QR';

  @override
  String get ticketsEmptyEyebrow => 'Digital wallet';

  @override
  String get ticketsEmptyReadyTitle => 'No ready tickets yet';

  @override
  String get ticketsEmptyReadyBody =>
      'Your active tickets will appear here after payment succeeds.';

  @override
  String get ticketsEmptyUsedTitle => 'No scanned tickets yet';

  @override
  String get ticketsEmptyUsedBody =>
      'Tickets already scanned at the gate will appear here.';

  @override
  String get ticketsEmptyCancelledTitle => 'No cancelled tickets';

  @override
  String get ticketsEmptyCancelledBody =>
      'Cancelled or refunded tickets will appear here.';

  @override
  String get ticketDetailTitle => 'Ticket details';

  @override
  String get ticketDetailEyebrow => 'Official pass // e-ticket';

  @override
  String get ticketDetailRetry => 'Try again';

  @override
  String get ticketDetailOwner => 'Holder';

  @override
  String get ticketDetailCode => 'Ticket code';

  @override
  String get ticketDetailStatus => 'Status';

  @override
  String get ticketDetailUsedAt => 'Used at';

  @override
  String get ticketDetailQrHint => 'Show this QR at the concert gate.';

  @override
  String get ticketDetailExpandQr => 'Enlarge QR';

  @override
  String get ticketDetailQrFullscreenTitle => 'Ticket QR';

  @override
  String get ticketDetailTransfer => 'Change holder';

  @override
  String get ticketDetailTransferTitle => 'Change ticket holder name';

  @override
  String get ticketDetailTransferLabel => 'New holder name';

  @override
  String get ticketDetailTransferHint => 'E.g. Ahmad Dahlan';

  @override
  String get ticketDetailTransferSubmit => 'Save';

  @override
  String get ticketDetailTransferSubmitting => 'Saving…';

  @override
  String get ticketDetailTransferInvalid =>
      'Holder name must be at least 2 characters.';

  @override
  String get ticketDetailTransferTooLong =>
      'Holder name must be at most 100 characters.';

  @override
  String get ticketDetailTransferSuccess => 'Ticket holder updated.';

  @override
  String get ticketDetailTransferDisabledHint =>
      'Used or cancelled tickets cannot be transferred.';

  @override
  String get ticketDetailUsedHint =>
      'This ticket has already been used, so it cannot be transferred.';

  @override
  String get ticketDetailQrPayloadLabel => 'QR payload';

  @override
  String get historyTitle => 'Order history';

  @override
  String get historyEyebrow => 'Viewer hub';

  @override
  String get historyRetry => 'Try again';

  @override
  String get historyRefresh => 'Refresh history';

  @override
  String get historyEmptyTitle => 'No orders yet';

  @override
  String get historyEmptyBody => 'Your orders will appear here after checkout.';

  @override
  String get historyBrowseCatalog => 'Browse catalog';

  @override
  String get historyStatusPaid => 'Paid';

  @override
  String get historyStatusPending => 'Awaiting payment';

  @override
  String get historyStatusCancelled => 'Cancelled';

  @override
  String get historyStatusExpired => 'Expired';

  @override
  String get historyStatusRefunded => 'Refunded';

  @override
  String get historyStatusUnknown => 'Unknown status';

  @override
  String historyItemsSummary(int count) {
    return '$count items';
  }

  @override
  String get historyDetailTitle => 'Order details';

  @override
  String get historyDetailRetry => 'Try again';

  @override
  String get historyDetailItems => 'Ticket details';

  @override
  String historyDetailDeadline(String deadline) {
    return 'Payment due $deadline';
  }

  @override
  String get historyDetailReceipt => 'View receipt';

  @override
  String get historyDetailReceiptReload => 'Reload receipt';

  @override
  String get historyDetailReceiptLoading => 'Loading receipt…';

  @override
  String get historyDetailReceiptTitle => 'Payment receipt';

  @override
  String get historyDetailReceiptShare => 'Share receipt';

  @override
  String get historyDetailReceiptCopied =>
      'Receipt summary copied to clipboard.';

  @override
  String historyDetailPaymentMethod(String method, String channel) {
    return '$method • $channel';
  }

  @override
  String get historyDetailResend => 'Resend e-tickets to email';

  @override
  String get historyDetailResending => 'Resending…';

  @override
  String get historyDetailResendTitle => 'Resend e-tickets?';

  @override
  String get historyDetailResendBody =>
      'E-tickets and receipt will be resent to your email.';

  @override
  String get historyDetailResendYes => 'Resend';

  @override
  String get historyDetailResendNo => 'Cancel';

  @override
  String get historyDetailResendSuccess => 'E-tickets resent to your email.';

  @override
  String get refundTitle => 'Refund status';

  @override
  String get refundRefresh => 'Refresh refunds';

  @override
  String get refundRetry => 'Try again';

  @override
  String get refundEmptyTitle => 'No refunds yet';

  @override
  String get refundEmptyBody =>
      'Refunds appear here when an organizer cancels an event.';

  @override
  String get refundStatusPending => 'Being processed';

  @override
  String get refundStatusCompleted => 'Completed';

  @override
  String get refundStatusUnknown => 'Unknown status';

  @override
  String get refundAmountLabel => 'Amount refunded';

  @override
  String get refundOrderLabel => 'Order';

  @override
  String refundRequestedAt(String date) {
    return 'Requested $date';
  }

  @override
  String refundProcessedAt(String date) {
    return 'Completed $date';
  }
}
