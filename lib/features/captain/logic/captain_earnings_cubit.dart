import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../wallet/data/wallet_repo.dart';
import 'captain_earnings_state.dart';

/// Cubit for Screen 8: Captain Earnings & Wallet (إيراداتي ومحفظتي وعمولة سكة 10%)
class CaptainEarningsCubit extends Cubit<CaptainEarningsState> {
  final WalletRepo _walletRepo;

  CaptainEarningsCubit({WalletRepo? walletRepo})
      : _walletRepo = walletRepo ?? WalletRepo(),
        super(const CaptainEarningsState()) {
    loadEarnings();
  }

  String _toArabicDigits(int value) {
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    final s = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final digit = int.tryParse(s[i]);
      if (digit != null) {
        buffer.write(arabic[digit]);
      } else {
        buffer.write(s[i]);
      }
    }
    return buffer.toString();
  }

  /// Load earnings and balance from Supabase backend
  Future<void> loadEarnings({String? captainId}) async {
    try {
      final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
      final effectiveCaptainId =
          captainId ?? user?.id ?? SupabaseConfig.currentUserId ?? '';
      if (effectiveCaptainId.isEmpty) return;

      final balanceData = await _walletRepo.getCaptainBalance(effectiveCaptainId);

      final outstanding = (balanceData['outstanding_due'] as num?)?.round() ?? 0;
      final totalEarned = (balanceData['total_earned'] as num?)?.round() ?? 0;
      final creditLimit = (balanceData['credit_limit'] as num?)?.round() ?? 500;
      final gross = totalEarned > 0 ? (totalEarned / 0.9).round() : 0;
      final fee = gross - totalEarned;

      emit(state.copyWith(
        outstandingDue: outstanding,
        creditLimit: creditLimit,
        netEarnings: _toArabicDigits(totalEarned),
        grossRevenue: _toArabicDigits(gross),
        platformFee: fee > 0 ? '-${_toArabicDigits(fee)}' : '٠',
      ));
    } catch (_) {
      // Keep clean defaults
    }
  }

  /// Select period filter (0 -> هذا الأسبوع, 1 -> الشهر الحالي, 2 -> إجمالي الرحلات)
  void selectPeriod(int index) {
    if (index == state.selectedPeriodIndex) return;

    emit(state.copyWith(
      selectedPeriodIndex: index,
    ));
  }

  /// Settle outstanding platform commission dues (via InstaPay or Vodafone Cash) and record in Supabase
  Future<void> settleOutstandingDues({
    String? captainId,
    String method = 'instapay',
  }) async {
    final amountToSettle = state.outstandingDue.toDouble();
    emit(state.copyWith(
      isSettled: true,
      outstandingDue: 0,
    ));

    try {
      final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
      final effectiveCaptainId =
          captainId ?? user?.id ?? SupabaseConfig.currentUserId ?? '';
      if (effectiveCaptainId.isNotEmpty && amountToSettle > 0) {
        await _walletRepo.settleOutstandingDues(
          captainId: effectiveCaptainId,
          amount: amountToSettle,
          method: method,
        );
      }
    } catch (_) {
      // Offline fallback already updated in state
    }
  }

  /// Reset settlement (for testing/mocking)
  void resetSettlement() {
    emit(state.copyWith(
      isSettled: false,
      outstandingDue: 0,
    ));
  }
}
