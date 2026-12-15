import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../data/e_ticket_models.dart';
import '../data/e_ticket_repository.dart';

// ─── List controller ───────────────────────────────────────────────

sealed class EticketListState {
  const EticketListState();
}

final class EticketListLoading extends EticketListState {
  const EticketListLoading();
}

final class EticketListFailed extends EticketListState {
  const EticketListFailed(this.kind);

  final ApiExceptionKind kind;
}

final class EticketListReady extends EticketListState {
  const EticketListReady(this.tickets);

  final List<EticketSummary> tickets;
}

class EticketListController extends Notifier<EticketListState> {
  @override
  EticketListState build() => const EticketListLoading();

  EticketRepository get _repo => ref.read(eticketRepositoryProvider);

  Future<void> load() async {
    state = const EticketListLoading();
    try {
      final tickets = await _repo.fetchTickets();
      if (!ref.mounted) return;
      state = EticketListReady(tickets);
    } on ApiException catch (e) {
      if (!ref.mounted) return;
      state = EticketListFailed(e.kind);
    } on Exception {
      if (!ref.mounted) return;
      state = const EticketListFailed(ApiExceptionKind.request);
    }
  }

  Future<void> retry() => load();
}

final eticketListControllerProvider =
    NotifierProvider<EticketListController, EticketListState>(
      EticketListController.new,
    );

// ─── Detail controller ────────────────────────────────────────────

sealed class EticketDetailState {
  const EticketDetailState();
}

final class EticketDetailLoading extends EticketDetailState {
  const EticketDetailLoading();
}

final class EticketDetailFailed extends EticketDetailState {
  const EticketDetailFailed(this.kind, {this.serverMessage});

  final ApiExceptionKind kind;
  final String? serverMessage;
}

final class EticketDetailReady extends EticketDetailState {
  const EticketDetailReady(this.ticket, {this.transferring = false, this.transferError});

  final EticketDetail ticket;
  final bool transferring;
  final EticketRejection? transferError;

  static const _absent = Object();

  EticketDetailReady copyWith({
    EticketDetail? ticket,
    bool? transferring,
    Object? transferError = _absent,
  }) =>
      EticketDetailReady(
        ticket ?? this.ticket,
        transferring: transferring ?? this.transferring,
        transferError: transferError == _absent
            ? this.transferError
            : transferError as EticketRejection?,
      );
}

class EticketRejection {
  const EticketRejection(this.kind, {this.serverMessage});

  final ApiExceptionKind kind;
  final String? serverMessage;
}

class EticketDetailController extends Notifier<EticketDetailState> {
  String _ticketCode = '';

  void setTicketCode(String code) {
    _ticketCode = code;
  }

  @override
  EticketDetailState build() => const EticketDetailLoading();

  EticketRepository get _repo => ref.read(eticketRepositoryProvider);

  EticketRejection _rejectionOf(Object e) => switch (e) {
        ApiException ex => EticketRejection(ex.kind, serverMessage: ex.serverMessage),
        _ => const EticketRejection(ApiExceptionKind.request),
      };

  Future<void> load(String ticketCode) async {
    _ticketCode = ticketCode;
    state = const EticketDetailLoading();
    try {
      final ticket = await _repo.fetchTicketDetail(ticketCode);
      if (!ref.mounted) return;
      state = EticketDetailReady(ticket);
    } on ApiException catch (e) {
      if (!ref.mounted) return;
      state = EticketDetailFailed(e.kind, serverMessage: e.serverMessage);
    } on Exception {
      if (!ref.mounted) return;
      state = const EticketDetailFailed(ApiExceptionKind.request);
    }
  }

  Future<void> retry() => load(_ticketCode);

  /// Transfer owner (nama pemegang tiket) — dari detail e-tiket (tiket 12).
  ///
  /// Body respons PATCH tidak dipercaya: setelah PATCH sukses, detail layar
  /// dimuat ulang lewat `GET /tickets/{code}` sehingga sukses hanya tampil
  /// bila data layar benar-benar konsisten (issue 04). Bila muat ulang gagal,
  /// layar tetap memakai data lama yang utuh dan error ditampilkan.
  Future<bool> transferOwner(String newName) async {
    final current = state;
    if (current is! EticketDetailReady) return false;
    if (current.transferring) return false;

    state = current.copyWith(transferring: true, transferError: null);
    try {
      await _repo.transferOwner(
        ticketCode: current.ticket.resolvedTicketCode,
        ownerName: newName,
      );
      final refreshed = await _repo.fetchTicketDetail(
        current.ticket.resolvedTicketCode,
      );
      if (!ref.mounted) return false;
      state = EticketDetailReady(refreshed);
      return true;
    } on ApiException catch (e) {
      if (!ref.mounted) return false;
      state = current.copyWith(
        transferring: false,
        transferError: _rejectionOf(e),
      );
      return false;
    } on Exception catch (e) {
      if (!ref.mounted) return false;
      state = current.copyWith(
        transferring: false,
        transferError: _rejectionOf(e),
      );
      return false;
    }
  }
}

final eticketDetailControllerProvider =
    NotifierProvider<EticketDetailController, EticketDetailState>(
      EticketDetailController.new,
    );
