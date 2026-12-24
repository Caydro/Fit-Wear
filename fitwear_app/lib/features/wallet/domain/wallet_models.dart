import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';

/// Where a withdrawal stands.
enum PayoutStatus { requested, approved, paid, rejected, failed }

/// Where a withdrawal goes.
enum PayoutMethod { bankAccount, mobileWallet }

/// What can be withdrawn now, and what is still held.
class WalletSummary extends Equatable {
  const WalletSummary({
    required this.available,
    required this.pending,
    required this.payoutMinimum,
    required this.payoutFee,
  });

  /// Ready to withdraw.
  final Money available;

  /// Held in escrow on deals where the member is paid when the buyer confirms.
  final Money pending;
  final Money payoutMinimum;
  final Money payoutFee;

  bool get canWithdraw => available.amountMinor >= payoutMinimum.amountMinor;

  @override
  List<Object?> get props => [available, pending, payoutMinimum, payoutFee];
}

/// One movement in the wallet.
class WalletEntry extends Equatable {
  const WalletEntry({required this.id, required this.type, required this.amount, this.at});

  final int id;
  final String type;

  /// Positive when money came in.
  final Money amount;
  final DateTime? at;

  @override
  List<Object?> get props => [id, type, amount, at];
}

/// One withdrawal.
class Payout extends Equatable {
  const Payout({
    required this.id,
    required this.status,
    required this.method,
    required this.amount,
    required this.fee,
    required this.net,
    this.destinationHint,
    this.createdAt,
  });

  final String id;
  final PayoutStatus status;
  final PayoutMethod method;
  final Money amount;
  final Money fee;
  final Money net;
  final String? destinationHint;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, status, method, amount, fee, net, destinationHint, createdAt];
}

/// What the member filled in to withdraw money.
class PayoutRequest extends Equatable {
  const PayoutRequest({
    required this.amountMinor,
    required this.method,
    required this.accountName,
    this.bankName,
    this.iban,
    this.walletPhone,
  });

  final int amountMinor;
  final PayoutMethod method;
  final String accountName;
  final String? bankName;
  final String? iban;
  final String? walletPhone;

  Map<String, dynamic> toApi() => {
    'amount_minor': amountMinor,
    'method': enumToApi(method),
    'account_name': accountName.trim(),
    if (method == PayoutMethod.bankAccount) ...{
      'bank_name': bankName?.trim(),
      'iban': iban?.replaceAll(' ', '').toUpperCase(),
    },
    if (method == PayoutMethod.mobileWallet) 'wallet_phone': walletPhone?.replaceAll(' ', ''),
  };

  @override
  List<Object?> get props => [amountMinor, method, accountName, bankName, iban, walletPhone];
}

/// One receipt or invoice in the list.
class InvoiceSummary extends Equatable {
  const InvoiceSummary({
    required this.number,
    required this.type,
    required this.total,
    required this.issuedAt,
  });

  final String number;
  final String type;
  final Money total;
  final DateTime issuedAt;

  @override
  List<Object?> get props => [number, type, total, issuedAt];
}
