import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/payment_model.dart';
import '../data/wallet_repo.dart';
import 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  final WalletRepo _walletRepo;

  WalletCubit({WalletRepo? walletRepo})
      : _walletRepo = walletRepo ?? WalletRepo(),
        super(
          WalletState(
            transactions: [
              PaymentModel(
                id: 'tx_01',
                userId: 'user_01',
                amount: 200.0,
                platformFee: 0.0,
                netAmount: 200.0,
                type: 'wallet_topup',
                status: 'completed',
                referenceNumber: 'INSTA-883921',
                createdAt: DateTime.now().subtract(const Duration(hours: 3)),
              ),
              PaymentModel(
                id: 'tx_02',
                userId: 'user_01',
                rideId: 'ride_102',
                amount: 45.0,
                platformFee: 4.5,
                netAmount: 40.5,
                type: 'ride_collection',
                status: 'completed',
                referenceNumber: 'SIKKA-39482',
                createdAt: DateTime.now().subtract(const Duration(days: 1)),
              ),
              PaymentModel(
                id: 'tx_03',
                userId: 'user_01',
                rideId: 'ride_098',
                amount: 35.0,
                platformFee: 3.5,
                netAmount: 31.5,
                type: 'ride_collection',
                status: 'completed',
                referenceNumber: 'SIKKA-19402',
                createdAt: DateTime.now().subtract(const Duration(days: 2)),
              ),
            ],
          ),
        );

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
