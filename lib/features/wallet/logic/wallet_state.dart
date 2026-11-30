import 'package:equatable/equatable.dart';
import '../data/payment_model.dart';

enum PaymentMethodType {
  cash,       // كاش مباشرة للكابتن
  wallet,     // رصيد محفظة سِكّة
  instapay,   // إنستاباي InstaPay
  vodafone,   // فودافون كاش ومحافظ إلكترونية
}

class WalletState extends Equatable {
  final double balance;
  final double outstandingDue;
  final double creditLimit;
  final bool isSuspended;
  final PaymentMethodType selectedPaymentMethod;
  final List<PaymentModel> transactions;
  final bool isLoading;
  final String? message;

  const WalletState({
    this.balance = 240.0,
    this.outstandingDue = 0.0,
    this.creditLimit = 500.0,
    this.isSuspended = false,
    this.selectedPaymentMethod = PaymentMethodType.cash,
    this.transactions = const [],
    this.isLoading = false,
    this.message,
  });

  WalletState copyWith({
    double? balance,
    double? outstandingDue,
    double? creditLimit,
    bool? isSuspended,
    PaymentMethodType? selectedPaymentMethod,
    List<PaymentModel>? transactions,
    bool? isLoading,
    String? message,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      outstandingDue: outstandingDue ?? this.outstandingDue,
      creditLimit: creditLimit ?? this.creditLimit,
      isSuspended: isSuspended ?? this.isSuspended,
      selectedPaymentMethod: selectedPaymentMethod ?? this.selectedPaymentMethod,
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
        balance,
        outstandingDue,
        creditLimit,
        isSuspended,
        selectedPaymentMethod,
        transactions,
        isLoading,
        message,
      ];
}
