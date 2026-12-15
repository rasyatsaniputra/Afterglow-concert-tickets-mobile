import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_exception.dart';
import '../../catalog/data/event_detail.dart';
import '../../catalog/data/event_detail_repository.dart';
import '../data/checkout_models.dart';
import '../data/checkout_repository.dart';
import '../data/order_pricing.dart';

/// Penyebab penolakan voucher/checkout: alasan spesifik dari backend bila
/// ada (voucher kedaluwarsa, kuota habis, …), selain itu jenis error untuk
/// dipetakan ke pesan l10n di layar.
class CheckoutRejection {
  const CheckoutRejection(this.kind, {this.serverMessage});

  final ApiExceptionKind kind;

  /// Alasan spesifik dari backend — null bila tidak ada (mis. server mati).
  final String? serverMessage;
}

/// Status layar checkout (tiket 09).
sealed class CheckoutState {
  const CheckoutState();
}

final class CheckoutLoading extends CheckoutState {
  const CheckoutLoading();
}

/// Gagal memuat detail event — pesan per jenis error + tombol coba lagi.
final class CheckoutLoadFailed extends CheckoutState {
  const CheckoutLoadFailed(this.kind);

  final ApiExceptionKind kind;
}

/// Detail event siap: kategori tiket bisa dipilih, voucher bisa dicoba,
/// dan ringkasan harga dihitung ulang pada setiap perubahan.
final class CheckoutReady extends CheckoutState {
  const CheckoutReady({
    required this.detail,
    this.quantities = const {},
    this.voucher,
    this.voucherError,
    this.submitting = false,
    this.submitError,
    this.completedOrder,
  });

  final EventDetail detail;

  /// Jumlah tiket terpilih per id kategori (0 = tidak dipilih).
  final Map<String, int> quantities;

  /// Pratinjau voucher yang sedang dipakai, atau null bila tidak ada.
  final VoucherPreview? voucher;

  /// Penolakan voucher terakhir — null bila tidak ada percobaan yang gagal.
  final CheckoutRejection? voucherError;

  /// Permintaan checkout sedang berjalan — tombol submit terkunci.
  final bool submitting;

  /// Penolakan checkout terakhir (kuota habis, server gagal, …).
  final CheckoutRejection? submitError;

  /// Pesanan yang berhasil dibuat — layar menampilkan ringkasan kode order.
  final CheckoutOrder? completedOrder;

  /// Subtotal dari pilihan tiket saat ini (harga × jumlah, dijumlahkan).
  int get subtotal {
    final byId = {
      for (final category in detail.categories) if (category.id != null)
        category.id!: category,
    };
    final selections = <OrderQuantity>[];
    for (final entry in quantities.entries) {
      if (entry.value <= 0) continue;
      final category = byId[entry.key];
      if (category != null) {
        selections.add((price: category.price.toInt(), qty: entry.value));
      }
    }
    return orderSubtotal(selections);
  }

  /// Ringkasan harga pesanan saat ini — subtotal dikurangi potongan voucher
  /// (bila ada) lalu ditambah biaya layanan, dihitung ulang pada setiap
  /// perubahan pilihan tiket.
  OrderTotals get totals => computeOrderTotals(
    subtotal: subtotal,
    discount: voucher?.discountAmount ?? 0,
  );

  /// Penanda "tidak diubah" untuk [copyWith] — field nullable bisa disetel
  /// `null` secara eksplisit (mis. menghapus voucher) tanpa kehilangan
  /// nilai lama pada field lain.
  static const _absent = Object();

  /// Salin state dengan perubahan; field yang tidak dikirim mempertahankan
  /// nilai lamanya.
  CheckoutReady copyWith({
    Map<String, int>? quantities,
    Object? voucher = _absent,
    Object? voucherError = _absent,
    bool? submitting,
    Object? submitError = _absent,
    Object? completedOrder = _absent,
  }) => CheckoutReady(
    detail: detail,
    quantities: quantities ?? this.quantities,
    voucher: voucher == _absent ? this.voucher : voucher as VoucherPreview?,
    voucherError: voucherError == _absent
        ? this.voucherError
        : voucherError as CheckoutRejection?,
    submitting: submitting ?? this.submitting,
    submitError: submitError == _absent
        ? this.submitError
        : submitError as CheckoutRejection?,
    completedOrder: completedOrder == _absent
        ? this.completedOrder
        : completedOrder as CheckoutOrder?,
  );
}

/// Controller checkout: memuat kategori tiket dari detail event, mengelola
/// pilihan jumlah per kategori (validasi kuota + maksimum per transaksi),
/// validasi voucher, dan submit pesanan.
class CheckoutController extends Notifier<CheckoutState> {
  CheckoutController(this.eventId);

  final String eventId;

  var _requestId = 0;

  @override
  CheckoutState build() {
    // Sesi berakhir: kosongkan checkout (issue 08) — pilihan, voucher, dan
    // order selesai milik akun sebelumnya tidak boleh terbawa.
    ref.listen<AsyncValue<bool>>(sessionControllerProvider, (previous, session) {
      // Hanya transisi Sign in → Sign out yang membersihkan; resolusi awal
      // sesi ke `false` bukan akhir sesi.
      if (previous?.value == true && session.value == false) {
        _resetForSessionEnd();
      }
    });
    return const CheckoutLoading();
  }

  void _resetForSessionEnd() {
    _requestId++;
    state = const CheckoutLoading();
  }

  /// Batas maksimum tiket per checkout yang disyaratkan backend (1–10).
  static const _maxPerCheckout = 10;

  CheckoutRepository get _repository => ref.read(checkoutRepositoryProvider);

  /// Muat detail event sebagai sumber kategori tiket; dipanggil saat layar
  /// dibuka dan oleh tombol coba lagi. Pilihan direset ke awal.
  Future<void> load() async {
    final requestId = ++_requestId;
    state = const CheckoutLoading();
    try {
      final detail = await ref
          .read(eventDetailRepositoryProvider)
          .fetchEventDetail(eventId);
      if (!ref.mounted || requestId != _requestId) return;
      state = CheckoutReady(detail: detail);
    } on ApiException catch (e) {
      if (!ref.mounted || requestId != _requestId) return;
      state = CheckoutLoadFailed(e.kind);
    } on Exception {
      if (!ref.mounted || requestId != _requestId) return;
      state = const CheckoutLoadFailed(ApiExceptionKind.request);
    }
  }

  Future<void> retry() => load();

  /// Batas atas jumlah untuk satu kategori: kuota tersedia, maksimum per
  /// transaksi kategori, dan batas checkout backend — yang paling kecil.
  int maxQtyFor(TicketCategory category) {
    final quota = category.quotaAvailable > 0 ? category.quotaAvailable : 0;
    final perTransaction = category.maxPerTransaction > 0
        ? category.maxPerTransaction
        : _maxPerCheckout;
    return [quota, perTransaction, _maxPerCheckout].reduce(
      (a, b) => a < b ? a : b,
    );
  }

  /// Naikkan jumlah satu kategori — mentok di batas kuota/per transaksi.
  int increment(String categoryId) {
    final current = _state.quantities[categoryId] ?? 0;
    final max = _maxFor(categoryId);
    if (current >= max) return current;
    _setQty(categoryId, current + 1);
    return current + 1;
  }

  /// Turunkan jumlah satu kategori — tidak pernah negatif.
  int decrement(String categoryId) {
    final current = _state.quantities[categoryId] ?? 0;
    if (current <= 0) return 0;
    _setQty(categoryId, current - 1);
    return current - 1;
  }

  /// Subtotal dari pilihan tiket saat ini.
  int get subtotal => _state.subtotal;

  /// Penyebab penolakan dari error apa pun: alasan backend bila ada,
  /// selain itu jenis error untuk pesan generik di layar.
  CheckoutRejection _rejectionOf(Object error) => switch (error) {
    ApiException e => CheckoutRejection(e.kind, serverMessage: e.serverMessage),
    _ => const CheckoutRejection(ApiExceptionKind.request),
  };

  /// Mencoba kode voucher: potongan tampil bila valid; ditolak dengan
  /// alasan (pesan backend untuk 4xx, jenis error untuk pesan generik).
  Future<void> applyVoucher(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty || subtotal <= 0) return;
    final requestId = _requestId;
    try {
      final voucher = await _repository.validateVoucher(
        code: trimmed,
        eventId: eventId,
        subtotal: subtotal,
      );
      if (!ref.mounted || requestId != _requestId) return;
      state = _state.copyWith(voucher: voucher, voucherError: null);
    } on ApiException catch (e) {
      if (!ref.mounted || requestId != _requestId) return;
      // Voucher yang sudah terpasang dipertahankan; alasan baru tampil.
      state = _state.copyWith(voucherError: _rejectionOf(e));
    } on Exception catch (e) {
      if (!ref.mounted || requestId != _requestId) return;
      state = _state.copyWith(voucherError: _rejectionOf(e));
    }
  }

  /// Menghapus voucher yang sedang dipakai; potongan hilang.
  void removeVoucher() {
    state = _state.copyWith(voucher: null, voucherError: null);
  }

  /// Membuat pesanan dari pilihan saat ini. Mengembalikan pesanan bila
  /// sukses; null bila ditolak (belum ada tiket, kuota, atau server).
  Future<CheckoutOrder?> submit() async {
    final current = _state;
    final items = <CheckoutItem>[];
    for (final entry in current.quantities.entries) {
      if (entry.value <= 0) continue;
      items.add(CheckoutItem(categoryId: entry.key, qty: entry.value));
    }
    if (items.isEmpty) return null;

    final requestId = _requestId;
    state = current.copyWith(submitting: true, submitError: null);
    try {
      final order = await _repository.checkout(
        eventId: eventId,
        items: items,
        voucherCode: current.voucher?.code,
      );
      if (!ref.mounted || requestId != _requestId) return null;
      state = _state.copyWith(submitting: false, completedOrder: order);
      return order;
    } on ApiException catch (e) {
      if (!ref.mounted || requestId != _requestId) return null;
      state = _state.copyWith(submitting: false, submitError: _rejectionOf(e));
      return null;
    } on Exception catch (e) {
      if (!ref.mounted || requestId != _requestId) return null;
      state = _state.copyWith(submitting: false, submitError: _rejectionOf(e));
      return null;
    }
  }

  CheckoutReady get _state {
    final current = state;
    if (current is CheckoutReady) return current;
    throw StateError('checkout belum siap');
  }

  TicketCategory? _findCategory(EventDetail detail, String id) {
    for (final category in detail.categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  TicketCategory? _categoryOf(String categoryId) =>
      _findCategory(_state.detail, categoryId);

  int _maxFor(String categoryId) {
    final category = _categoryOf(categoryId);
    return category == null ? 0 : maxQtyFor(category);
  }

  void _setQty(String categoryId, int qty) {
    state = _state.copyWith(
      quantities: {..._state.quantities, categoryId: qty},
      submitError: null,
    );
    // Subtotal berubah — pratinjau voucher terpasang divalidasi ulang di
    // latar agar potongan yang tampil tidak basi (mis. potongan persen
    // terhadap subtotal lama, atau minimum belanja tak terpenuhi lagi).
    if (_state.voucher != null) {
      unawaited(_revalidateVoucher());
    }
  }

  /// Voucher terpasang divalidasi ulang terhadap subtotal terkini. Bila
  /// tidak lagi berlaku (kedaluwarsa, minimum belanja, kuota habis),
  /// voucher dilepas dan alasannya tampil.
  Future<void> _revalidateVoucher() async {
    final code = _state.voucher?.code;
    if (code == null) return;
    final requestId = _requestId;
    try {
      final voucher = await _repository.validateVoucher(
        code: code,
        eventId: eventId,
        subtotal: subtotal,
      );
      if (!ref.mounted || requestId != _requestId) return;
      // Pengguna mungkin mengganti/menghapus voucher saat proses berjalan;
      // jangan timpa keputusan itu dengan hasil usang.
      if (_state.voucher?.code != code) return;
      state = _state.copyWith(voucher: voucher, voucherError: null);
    } on ApiException catch (e) {
      if (!ref.mounted || requestId != _requestId || _state.voucher?.code != code) return;
      state = _state.copyWith(voucher: null, voucherError: _rejectionOf(e));
    } on Exception catch (e) {
      if (!ref.mounted || requestId != _requestId || _state.voucher?.code != code) return;
      state = _state.copyWith(voucher: null, voucherError: _rejectionOf(e));
    }
  }
}

final checkoutControllerProvider =
    NotifierProvider.family<CheckoutController, CheckoutState, String>(
      CheckoutController.new,
    );
