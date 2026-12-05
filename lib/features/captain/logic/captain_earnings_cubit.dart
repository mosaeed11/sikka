import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../wallet/data/wallet_repo.dart';
import 'captain_earnings_state.dart';

/// Cubit for Captain Earnings & Wallet (إيراداتي ومحفظتي وعمولة سكة 10%)
class CaptainEarningsCubit extends Cubit<CaptainEarningsState> {
  final WalletRepo _walletRepo;

  CaptainEarningsCubit({WalletRepo? walletRepo, CaptainEarningsState? initialState})
      : _walletRepo = walletRepo ?? WalletRepo(),
        super(initialState ?? const CaptainEarningsState()) {
    if (initialState == null) {
      loadEarnings();
    }
  }

  /// Load earnings, balance, and transactions from Supabase backend
  Future<void> loadEarnings({String? captainId}) async {
    try {
      final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
      final effectiveCaptainId =
          captainId ?? user?.id ?? SupabaseConfig.currentUserId ?? '';
      if (effectiveCaptainId.isEmpty) return;

      final balanceData = await _walletRepo.getCaptainBalance(effectiveCaptainId);
      final txs = await _walletRepo.getRecentTransactions(effectiveCaptainId);
      if (isClosed) return;

      final outstanding = (balanceData['outstanding_due'] as num?)?.round() ?? 0;
      final totalEarned = (balanceData['total_earned'] as num?)?.round() ?? 0;
      final creditLimit = (balanceData['credit_limit'] as num?)?.round() ?? 500;
      final gross = totalEarned > 0 ? (totalEarned / 0.9).round() : 0;
      final fee = gross - totalEarned;
      final rideCollections = txs.where((t) => t.type == 'ride_collection').toList();
      final ridesCount = rideCollections.length;
      final avg = ridesCount > 0 ? (totalEarned / ridesCount).round() : 0;

      emit(state.copyWith(
        outstandingDue: outstanding,
        creditLimit: creditLimit,
        netEarnings: toArabicDigits(totalEarned),
        grossRevenue: toArabicDigits(gross),
        platformFee: fee > 0 ? '-${toArabicDigits(fee)}' : '٠',
        completedRidesCount: ridesCount,
        averagePerRide: toArabicDigits(avg),
        recentTransactions: txs,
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
      // Already updated locally
    }
  }

  /// Reset settlement state
  void resetSettlement() {
    emit(state.copyWith(
      isSettled: false,
      outstandingDue: 0,
    ));
  }
}
