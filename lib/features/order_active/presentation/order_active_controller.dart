import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_exception.dart';
import '../data/order_active_models.dart';
import '../data/order_active_repository.dart';

/// Launcher browser eksternal — produksi memakai `url_launcher`;
/// test menggantinya lewat parameter provider (pola detail event).
typedef UrlLauncher = Future<bool> Function(Uri url);

Future<bool> _defaultLauncher(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

/// Status sinkronisasi (polling / manual refresh) untuk membedakan loading
/// awal dan refresh.
sealed class ActiveOrderState {
  const ActiveOrderState();
}

final class ActiveOrderLoading extends ActiveOrderState {
  const ActiveOrderLoading();
}

final class ActiveOrderEmpty extends ActiveOrderState {
  const ActiveOrderEmpty();
}

final class ActiveOrderLoadFailed extends ActiveOrderState {
  const ActiveOrderLoadFailed(this.kind);

  final ApiExceptionKind kind;
}

final class ActiveOrderReady extends ActiveOrderState {
  const ActiveOrderReady({
    required this.order,
    this.syncing = false,
    this.syncError,
    this.paying = false,
    this.payError,
    this.cancelling = false,
    this.cancelError,
    this.receipt,
    this.receiptLoading = false,
    this.receiptError,
  });

  final ActiveOrder order;

  /// Manual refresh / polling sedang berjalan.
  final bool syncing;

  /// Error sinkronisasi terakhir — ditampilkan sebagai snack/error.
  final ActiveOrderRejection? syncError;

  /// Mock pay sedang berjalan.
  final bool paying;

  /// Error saat mock pay.
  final ActiveOrderRejection? payError;

  /// Batal sedang berjalan.
  final bool cancelling;

  /// Error saat batal.
  final ActiveOrderRejection? cancelError;

  /// Kuitansi bila sudah dimuat (setelah paid).
  final OrderReceipt? receipt;

  final bool receiptLoading;

  final ActiveOrderRejection? receiptError;

  bool get isPending => order.isPending;
  bool get isPaid => order.isPaid;
  bool get isExpired => order.isExpired;
  bool get isRefunded => order.isRefunded;
  bool get isTerminal => order.isTerminal;

  static const _absent = Object();

  ActiveOrderReady copyWith({
    ActiveOrder? order,
    bool? syncing,
    Object? syncError = _absent,
    bool? paying,
    Object? payError = _absent,
    bool? cancelling,
    Object? cancelError = _absent,
    Object? receipt = _absent,
    bool? receiptLoading,
    Object? receiptError = _absent,
  }) => ActiveOrderReady(
    order: order ?? this.order,
    syncing: syncing ?? this.syncing,
    syncError: syncError == _absent
        ? this.syncError
        : syncError as ActiveOrderRejection?,
    paying: paying ?? this.paying,
    payError: payError == _absent ? this.payError : payError as ActiveOrderRejection?,
    cancelling: cancelling ?? this.cancelling,
    cancelError: cancelError == _absent
        ? this.cancelError
        : cancelError as ActiveOrderRejection?,
    receipt: receipt == _absent ? this.receipt : receipt as OrderReceipt?,
    receiptLoading: receiptLoading ?? this.receiptLoading,
    receiptError: receiptError == _absent
        ? this.receiptError
        : receiptError as ActiveOrderRejection?,
  );
}

/// Akhir flow pembatalan — layar kembali / menampilkan empty.
final class ActiveOrderCancelled extends ActiveOrderState {
  const ActiveOrderCancelled();
}

/// Payload error generik untuk layar.
class ActiveOrderRejection {
  const ActiveOrderRejection(this.kind, {this.serverMessage})
      : isLaunchFailed = false;

  /// Kegagalan membuka browser checkout Xendit — screen memakai key ARB
  /// khusus; tidak ada pesan server.
  const ActiveOrderRejection.launchFailed()
      : kind = ApiExceptionKind.request,
        serverMessage = null,
        isLaunchFailed = true;

  final ApiExceptionKind kind;
  final String? serverMessage;

  /// True bila error ini dari kegagalan membuka launcher browser Xendit.
  final bool isLaunchFailed;
}

/// Controller order aktif (tiket 10): muat order aktif, refresh manual /
/// polling sync, mock-pay atau Xendit browser launch, kuitansi, dan cancel sebelum bayar.
class OrderActiveController extends Notifier<ActiveOrderState> {
  OrderActiveController({UrlLauncher? urlLauncher})
      : _urlLauncher = urlLauncher ?? _defaultLauncher;

  final UrlLauncher _urlLauncher;
  Timer? _pollTimer;
  var _requestId = 0;

  @override
  ActiveOrderState build() {
    ref.onDispose(() => _cancelPoll());
    // Sesi berakhir: kosongkan order aktif dan hentikan polling (issue 08)
    // — polling yang tertinggal akan menyinkronkan kode order akun lama
    // dengan token akun berikutnya.
    ref.listen<AsyncValue<bool>>(sessionControllerProvider, (previous, session) {
      // Hanya transisi Sign in → Sign out yang membersihkan; resolusi awal
      // sesi ke `false` bukan akhir sesi.
      if (previous?.value == true && session.value == false) {
        _resetForSessionEnd();
      }
    });
    return const ActiveOrderLoading();
  }

  void _resetForSessionEnd() {
    _requestId++;
    _cancelPoll();
    state = const ActiveOrderLoading();
  }

  OrderActiveRepository get _repo => ref.read(orderActiveRepositoryProvider);

  ActiveOrderRejection _rejectionOf(Object e) => switch (e) {
    ApiException ex => ActiveOrderRejection(
      ex.kind,
      serverMessage: ex.serverMessage,
    ),
    _ => const ActiveOrderRejection(ApiExceptionKind.request),
  };

  Future<void> load() async {
    final requestId = ++_requestId;
    _cancelPoll();
    state = const ActiveOrderLoading();
    try {
      final order = await _repo.fetchActiveOrder();
      if (!ref.mounted || requestId != _requestId) return;
      if (order == null) {
        state = const ActiveOrderEmpty();
      } else {
        state = ActiveOrderReady(order: order);
        _maybeAutoReceipt(order);
      }
    } on ApiException catch (e) {
      if (!ref.mounted || requestId != _requestId) return;
      state = ActiveOrderLoadFailed(e.kind);
    } on Exception {
      if (!ref.mounted || requestId != _requestId) return;
      state = const ActiveOrderLoadFailed(ApiExceptionKind.request);
    }
  }

  Future<void> retry() => load();

  /// Manual refresh — sinkronisasi status (POST sync-payment) bila order
  /// aktif masih pending; bila tidak, fetch ulang active-order.
  Future<void> refresh() async {
    final current = state;
    if (current is ActiveOrderReady) {
      // Guard in-flight: polling 10 detik dan tap manual tidak boleh
      // menumpuk sync-payment yang tumpang-tindih.
      if (current.syncing) return;
      final requestId = _requestId;
      state = current.copyWith(syncing: true, syncError: null);
      try {
        final updated = await _repo.syncPayment(current.order.orderCode);
        if (!ref.mounted || requestId != _requestId) return;
        state = current.copyWith(
          order: updated,
          syncing: false,
          syncError: null,
        );
        _maybeAutoReceipt(updated);
        if (updated.isTerminal) _cancelPoll();
      } on ApiException catch (e) {
        if (!ref.mounted || requestId != _requestId) return;
        // Bila sync-payment ditolak (mis. order bukan pending di Xendit),
        // jatuh ke fetch detail agar pesan error tidak mengunci layar.
        try {
          final detail = await _repo.fetchOrderDetail(current.order.orderCode);
          if (!ref.mounted || requestId != _requestId) return;
          state = current.copyWith(
            order: detail,
            syncing: false,
            syncError: null,
          );
          _maybeAutoReceipt(detail);
          if (detail.isTerminal) _cancelPoll();
        } catch (_) {
          if (!ref.mounted || requestId != _requestId) return;
          state = current.copyWith(syncing: false, syncError: _rejectionOf(e));
        }
      } on Exception catch (e) {
        if (!ref.mounted || requestId != _requestId) return;
        state = current.copyWith(syncing: false, syncError: _rejectionOf(e));
      }
    } else {
      await load();
    }
  }

  /// Refresh bila pesanan masih pending — dipanggil saat aplikasi kembali ke
  /// foreground dari halaman checkout Xendit di browser, agar status tidak
  /// menunggu tick polling berikutnya.
  Future<void> resumeRefresh() async {
    final current = state;
    if (current is! ActiveOrderReady || !current.isPending) return;
    await refresh();
  }

  /// Polling berkala status pembayaran — diminta spec (sinkronisasi status
  /// manual refresh atau polling). Interval 10 detik.
  void startPolling() {
    _cancelPoll();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      if (!ref.mounted) return;
      final current = state;
      if (current is! ActiveOrderReady || !current.isPending) {
        _cancelPoll();
        return;
      }
      await refresh();
    });
  }

  void stopPolling() => _cancelPoll();

  void _cancelPoll() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// Bayar pesanan:
  /// - `payment_url` absolut (Xendit hosted checkout) → buka di browser eksternal.
  /// - `payment_url` relatif → mock-pay (dev mode).
  Future<bool> pay() async {
    final current = state;
    if (current is! ActiveOrderReady) return false;
    if (current.paying || current.cancelling) return false;

    // Jalur Xendit: payment_url absolut → launcher browser eksternal.
    if (current.order.hasAbsolutePaymentUrl) {
      return _launchXenditCheckout(current);
    }

    return _mockPay(current);
  }

  /// Buka halaman checkout Xendit di browser eksternal.
  Future<bool> _launchXenditCheckout(ActiveOrderReady current) async {
    final url = Uri.parse(current.order.paymentUrl!);
    final requestId = _requestId;
    state = current.copyWith(paying: true, payError: null);
    bool launched;
    try {
      launched = await _urlLauncher(url);
    } on Exception {
      launched = false;
    }
    if (!ref.mounted || requestId != _requestId) return false;
    if (!launched) {
      state = current.copyWith(
        paying: false,
        payError: const ActiveOrderRejection.launchFailed(),
      );
      return false;
    }
    // Sukses: launcher terbuka, polling melanjutkan konvergensi status.
    state = current.copyWith(paying: false, payError: null);
    return true;
  }

  /// Mock pay — POST /payments/mock-pay/{code}. Backend menerbitkan tiket.
  /// Setelah sukses, langsung muat detail order dan kuitansi.
  Future<bool> _mockPay(ActiveOrderReady current) async {
    final requestId = _requestId;
    state = current.copyWith(paying: true, payError: null);
    try {
      await _repo.mockPay(current.order.orderCode);
      if (!ref.mounted || requestId != _requestId) return false;
      // Ambil detail terbaru — status akan menjadi paid.
      final updated = await _repo.fetchOrderDetail(current.order.orderCode);
      if (!ref.mounted || requestId != _requestId) return false;
      state = ActiveOrderReady(order: updated);
      _maybeAutoReceipt(updated);
      _cancelPoll();
      return true;
    } on ApiException catch (e) {
      if (!ref.mounted || requestId != _requestId) return false;
      state = current.copyWith(paying: false, payError: _rejectionOf(e));
      return false;
    } on Exception catch (e) {
      if (!ref.mounted || requestId != _requestId) return false;
      state = current.copyWith(paying: false, payError: _rejectionOf(e));
      return false;
    }
  }

  /// Membatalkan order pending — POST cancel.
  Future<bool> cancel() async {
    final current = state;
    if (current is! ActiveOrderReady) return false;
    if (current.cancelling || current.paying) return false;

    final requestId = _requestId;
    state = current.copyWith(cancelling: true, cancelError: null);
    try {
      await _repo.cancelOrder(current.order.orderCode);
      if (!ref.mounted || requestId != _requestId) return false;
      _cancelPoll();
      state = const ActiveOrderCancelled();
      return true;
    } on ApiException catch (e) {
      if (!ref.mounted || requestId != _requestId) return false;
      state = current.copyWith(cancelling: false, cancelError: _rejectionOf(e));
      return false;
    } on Exception catch (e) {
      if (!ref.mounted || requestId != _requestId) return false;
      state = current.copyWith(cancelling: false, cancelError: _rejectionOf(e));
      return false;
    }
  }

  /// Muat kuitansi bila order telah paid — dipanggil manual dan otomatis
  /// saat state menjadi paid.
  Future<void> loadReceipt() async {
    final current = state;
    if (current is! ActiveOrderReady) return;
    final requestId = _requestId;
    state = current.copyWith(
      receiptLoading: true,
      receiptError: null,
    );
    try {
      final receipt = await _repo.fetchReceipt(current.order.orderCode);
      if (!ref.mounted || requestId != _requestId) return;
      final again = state;
      if (again is ActiveOrderReady) {
        state = again.copyWith(receipt: receipt, receiptLoading: false);
      }
    } on ApiException catch (e) {
      if (!ref.mounted || requestId != _requestId) return;
      final again = state;
      if (again is ActiveOrderReady) {
        state = again.copyWith(
          receiptLoading: false,
          receiptError: _rejectionOf(e),
        );
      }
    } on Exception catch (e) {
      if (!ref.mounted || requestId != _requestId) return;
      final again = state;
      if (again is ActiveOrderReady) {
        state = again.copyWith(
          receiptLoading: false,
          receiptError: _rejectionOf(e),
        );
      }
    }
  }

  void _maybeAutoReceipt(ActiveOrder order) {
    if (!order.isPaid) return;
    // Jangan block — kuitansi dimuat di latar.
    unawaited(loadReceipt());
  }


}

final orderActiveControllerProvider =
    NotifierProvider<OrderActiveController, ActiveOrderState>(
      OrderActiveController.new,
    );
