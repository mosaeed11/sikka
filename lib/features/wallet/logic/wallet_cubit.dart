import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../data/wallet_repo.dart';
import 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  final WalletRepo _walletRepo;

  WalletCubit({WalletRepo? walletRepo, WalletState? initialState})
      : _walletRepo = walletRepo ?? WalletRepo(),
        super(initialState ?? const WalletState()) {
    if (initialState == null) {
      loadWalletData();
    }
  }

  String get _currentUserId {
    final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
    return user?.id ?? SupabaseConfig.currentUserId ?? '';
  }

  /// Select payment method
  void selectPaymentMethod(PaymentMethodType method) {
    emit(state.copyWith(selectedPaymentMethod: method));
  }

  /// Load real transactions and compute balance from Supabase
  Future<void> loadWalletData({String? userId}) async {
    final uid = userId ?? _currentUserId;
    if (uid.isEmpty) return;

    emit(state.copyWith(isLoading: true));
    try {
      final txs = await _walletRepo.getRecentTransactions(uid);
      if (isClosed) return;

      double computedBalance = 0.0;
      for (final tx in txs) {
        if (tx.type == 'wallet_topup') {
          computedBalance += tx.amount;
        } else if (tx.type == 'platform_commission' || tx.type == 'settlement') {
          computedBalance -= tx.amount;
        }
      }
      if (computedBalance < 0) computedBalance = 0.0;

      emit(state.copyWith(
        balance: computedBalance,
        transactions: txs,
        isLoading: false,
      ));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(isLoading: false));
    }
  }

  /// Top-up wallet balance and save transaction to Supabase
  Future<void> topUpWallet(double amount, String method) async {
    if (amount <= 0) return;
    emit(state.copyWith(isLoading: true));

    final uid = _currentUserId;
    final newTx = await _walletRepo.topUpWallet(
      userId: uid,
      amount: amount,
      method: method,
    );
    if (isClosed) return;

    final newBalance = state.balance + amount;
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
    await loadWalletData(userId: userId);
  }

  /// Load captain balance and dues if captain
  Future<void> loadCaptainBalance(String captainId) async {
    if (captainId.isEmpty) return;
    emit(state.copyWith(isLoading: true));
    try {
      final data = await _walletRepo.getCaptainBalance(captainId);
      if (isClosed) return;
      emit(state.copyWith(
        outstandingDue: (data['outstanding_due'] as num?)?.toDouble() ?? 0.0,
        creditLimit: (data['credit_limit'] as num?)?.toDouble() ?? 500.0,
        isSuspended: data['is_suspended'] == true,
        isLoading: false,
      ));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(isLoading: false));
    }
  }
}
