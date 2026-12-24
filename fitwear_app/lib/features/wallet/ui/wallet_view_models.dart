import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/utils/idempotency_key.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/wallet/data/wallet_repository.dart';
import 'package:fit_wear/features/wallet/domain/wallet_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The balance and the withdrawals.
class WalletState extends Equatable {
  const WalletState({
    this.status = LoadStatus.loading,
    this.summary,
    this.payouts = const [],
    this.failure,
  });

  final LoadStatus status;
  final WalletSummary? summary;
  final List<Payout> payouts;
  final Failure? failure;

  @override
  List<Object?> get props => [status, summary, payouts, failure];
}

/// S50 wallet: balances and payouts. The movement history is a separate paged list.
class WalletViewModel extends Cubit<WalletState> {
  WalletViewModel(this._wallet) : super(const WalletState());

  final WalletRepository _wallet;

  Future<void> load() async {
    final summary = await _wallet.summary();
    final payouts = await _wallet.payouts();
    if (isClosed) return;
    switch (summary) {
      case Ok(:final value):
        emit(
          WalletState(
            status: LoadStatus.ready,
            summary: value,
            payouts: payouts.valueOrNull ?? const [],
          ),
        );
      case Err(:final failure):
        emit(WalletState(status: LoadStatus.failure, failure: failure));
    }
  }
}

/// The wallet's history, page by page.
class WalletEntriesViewModel extends PagedListViewModel<WalletEntry> {
  WalletEntriesViewModel(this._wallet);

  final WalletRepository _wallet;

  @override
  Future<Result<CursorPage<WalletEntry>>> fetchPage(String? cursor, CancelToken cancelToken) =>
      _wallet.entries(cursor, cancelToken: cancelToken);

  @override
  Object idOf(WalletEntry item) => item.id;
}

/// The invoices, page by page, and a short-lived link to each PDF.
class InvoicesViewModel extends PagedListViewModel<InvoiceSummary> {
  InvoicesViewModel(this._wallet);

  final WalletRepository _wallet;

  @override
  Future<Result<CursorPage<InvoiceSummary>>> fetchPage(String? cursor, CancelToken cancelToken) =>
      _wallet.invoices(cursor, cancelToken: cancelToken);

  @override
  Object idOf(InvoiceSummary item) => item.number;

  /// A fresh signed link each time (they expire after a few minutes).
  Future<Result<Uri>> linkFor(InvoiceSummary invoice) => _wallet.invoiceLink(invoice.number);
}

/// The fields that can have a mistake.
enum PayoutField { amount, accountName, bankName, iban, walletPhone }

/// The withdrawal form and its mistakes.
class PayoutFormState extends Equatable {
  const PayoutFormState({
    required this.summary,
    this.method = PayoutMethod.mobileWallet,
    this.amountMinor,
    this.accountName = '',
    this.bankName = '',
    this.iban = '',
    this.walletPhone = '',
    this.showProblems = false,
    this.isSubmitting = false,
    this.failure,
    this.result,
  });

  final WalletSummary summary;
  final PayoutMethod method;
  final int? amountMinor;
  final String accountName;
  final String bankName;
  final String iban;
  final String walletPhone;
  final bool showProblems;
  final bool isSubmitting;
  final Failure? failure;
  final Payout? result;

  static final _iban = RegExp(r'^EG\d{27}$');
  static final _phone = RegExp(r'^(\+20|0)1[0125]\d{8}$');

  /// What the member receives after the fee.
  int get netMinor => (amountMinor ?? 0) - summary.payoutFee.amountMinor;

  Set<PayoutField> get problems {
    final amount = amountMinor ?? 0;
    return {
      if (amount < summary.payoutMinimum.amountMinor ||
          amount > summary.available.amountMinor ||
          amount <= summary.payoutFee.amountMinor)
        PayoutField.amount,
      if (accountName.trim().isEmpty) PayoutField.accountName,
      if (method == PayoutMethod.bankAccount && bankName.trim().isEmpty) PayoutField.bankName,
      if (method == PayoutMethod.bankAccount &&
          !_iban.hasMatch(iban.replaceAll(' ', '').toUpperCase()))
        PayoutField.iban,
      if (method == PayoutMethod.mobileWallet && !_phone.hasMatch(walletPhone.replaceAll(' ', '')))
        PayoutField.walletPhone,
    };
  }

  PayoutFormState copyWith({
    PayoutMethod? method,
    int? amountMinor,
    bool clearAmount = false,
    String? accountName,
    String? bankName,
    String? iban,
    String? walletPhone,
    bool? showProblems,
    bool? isSubmitting,
    Failure? failure,
    Payout? result,
  }) => PayoutFormState(
    summary: summary,
    method: method ?? this.method,
    amountMinor: clearAmount ? null : (amountMinor ?? this.amountMinor),
    accountName: accountName ?? this.accountName,
    bankName: bankName ?? this.bankName,
    iban: iban ?? this.iban,
    walletPhone: walletPhone ?? this.walletPhone,
    showProblems: showProblems ?? this.showProblems,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    failure: failure,
    result: result ?? this.result,
  );

  @override
  List<Object?> get props => [
    summary,
    method,
    amountMinor,
    accountName,
    bankName,
    iban,
    walletPhone,
    showProblems,
    isSubmitting,
    failure,
    result,
  ];
}

/// S51 withdraw to a bank account or mobile wallet.
class PayoutFormViewModel extends Cubit<PayoutFormState> {
  PayoutFormViewModel(this._wallet, WalletSummary summary)
    : super(PayoutFormState(summary: summary));

  final WalletRepository _wallet;
  final String _idempotencyKey = newIdempotencyKey();

  void setMethod(PayoutMethod method) => emit(state.copyWith(method: method));
  void setAmount(int? minor) =>
      emit(minor == null ? state.copyWith(clearAmount: true) : state.copyWith(amountMinor: minor));
  void setAccountName(String value) => emit(state.copyWith(accountName: value));
  void setBankName(String value) => emit(state.copyWith(bankName: value));
  void setIban(String value) => emit(state.copyWith(iban: value));
  void setWalletPhone(String value) => emit(state.copyWith(walletPhone: value));

  /// Withdraw everything available.
  void useAll() => setAmount(state.summary.available.amountMinor);

  Future<void> submit() async {
    if (state.isSubmitting || state.result != null) return;
    if (state.problems.isNotEmpty) {
      emit(state.copyWith(showProblems: true));
      return;
    }
    emit(state.copyWith(isSubmitting: true));
    final result = await _wallet.requestPayout(
      PayoutRequest(
        amountMinor: state.amountMinor!,
        method: state.method,
        accountName: state.accountName,
        bankName: state.bankName,
        iban: state.iban,
        walletPhone: state.walletPhone,
      ),
      idempotencyKey: _idempotencyKey,
    );
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(isSubmitting: false, result: value));
      case Err(:final failure):
        emit(state.copyWith(isSubmitting: false, failure: failure));
    }
  }
}
