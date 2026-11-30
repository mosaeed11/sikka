import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/payment_model.dart';
import '../data/wallet_repo.dart';
import 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  final WalletRepo _walletRepo;

  WalletCubit({WalletRepo? walletRepo, WalletState? initialState})
      : _walletRepo = walletRepo ?? WalletRepo(),
        super(initialState ?? const WalletState());

  /// Select payment method
  void selectPaymentMethod(PaymentMethodType method) {
    emit(state.copyWith(selectedPaymentMethod: method));
  }

  /// Top-up wallet balance
  Future<void> topUpWallet(double amount, String method) async {
    if (amount <= 0) return;
    emit(state.copyWith(isLoading: true));

    final newBalance = state.balance + amount;
    final newTx = PaymentModel(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'user_01',
      amount: amount,
      platformFee: 0.0,
      netAmount: amount,
      type: 'wallet_topup',
      status: 'completed',
      referenceNumber: 'TOPUP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      createdAt: DateTime.now(),
    );

    final updatedTxList = [newTx, ...state.transactions];

    emit(state.copyWith(
      balance: newBalance,
      transactions: updatedTxList,
      isLoading: false,
      message: 'تم شحن المحفظة بنجاح بمبلغ ${amount.toInt()} ج.م عبر $method',
    ));
  }

  /// Load recent transactions from Supabase
  Future<void> loadTransactions(String userId) async {
    if (userId.isEmpty) return;
    emit(state.copyWith(isLoading: true));
    try {
      final txs = await _walletRepo.getRecentTransactions(userId);
      emit(state.copyWith(
        transactions: txs,
        isLoading: false,
      ));
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  /// Load captain balance and dues if captain
  Future<void> loadCaptainBalance(String captainId) async {
    emit(state.copyWith(isLoading: true));
    try {
      final data = await _walletRepo.getCaptainBalance(captainId);
      emit(state.copyWith(
        outstandingDue: (data['outstanding_due'] as num?)?.toDouble() ?? 0.0,
        creditLimit: (data['credit_limit'] as num?)?.toDouble() ?? 500.0,
        isSuspended: data['is_suspended'] == true,
        isLoading: false,
      ));
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }
}
