import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import 'payment_model.dart';

/// Repository for Captain Balances, 10% Platform Commission, and InstaPay Settlement
class WalletRepo {
  final SupabaseClient? _client;

  WalletRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

  /// Fetch captain balance and outstanding dues
  Future<Map<String, dynamic>> getCaptainBalance(String captainId) async {
    if (!isConnected) {
      return {
        'outstanding_due': 0.0,
        'credit_limit': 500.0,
        'total_earned': 0.0,
        'is_suspended': false,
      };
    }

    try {
      final response = await _client!
          .from('captain_balances')
          .select()
          .eq('captain_id', captainId)
          .maybeSingle();

      if (response == null) {
        return {
          'outstanding_due': 0.0,
          'credit_limit': 500.0,
          'total_earned': 0.0,
          'is_suspended': false,
        };
      }

      return response;
    } catch (e) {
      debugPrint('Error in WalletRepo.getCaptainBalance: $e');
      return {
        'outstanding_due': 0.0,
        'credit_limit': 500.0,
        'total_earned': 0.0,
        'is_suspended': false,
      };
    }
  }

  /// Confirm cash received for a completed ride and record 10% Sikka commission
  Future<PaymentModel> confirmCashReceived({
    required String rideId,
    required String captainId,
    required double collectionAmount,
  }) async {
    final fee = collectionAmount * 0.10; // Sikka 10% fixed fee
    final net = collectionAmount - fee;

    if (!isConnected) {
      return PaymentModel(
        id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
        rideId: rideId,
        userId: captainId,
        amount: collectionAmount,
        platformFee: fee,
        netAmount: net,
        type: 'ride_collection',
      );
    }

    try {
      final response = await _client!
          .from('transactions')
          .insert({
            'ride_id': rideId,
            'user_id': captainId,
            'amount': collectionAmount,
            'platform_fee': fee,
            'net_amount': net,
            'type': 'ride_collection',
            'status': 'completed',
          })
          .select()
          .single();

      // Update captain balance table
      await _client.rpc('record_captain_ride_commission', params: {
        'p_captain_id': captainId,
        'p_fee': fee,
        'p_earned': net,
      }).catchError((_) {});

      return PaymentModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in WalletRepo.confirmCashReceived: $e');
      return PaymentModel(
        id: 'pay_err',
        rideId: rideId,
        userId: captainId,
        amount: collectionAmount,
        platformFee: fee,
        netAmount: net,
        type: 'ride_collection',
      );
    }
  }

  /// Settle outstanding platform commission dues (via InstaPay or electronic pay)
  Future<bool> settleOutstandingDues({
    required String captainId,
    required double amount,
    String method = 'instapay',
  }) async {
    if (!isConnected) {
      debugPrint('ℹ️ WalletRepo: Settle dues offline success');
      return true;
    }

    try {
      // Record settlement transaction
      await _client!.from('transactions').insert({
        'user_id': captainId,
        'amount': amount,
        'platform_fee': 0.0,
        'net_amount': amount,
        'type': 'settlement',
        'status': 'completed',
        'reference_number': 'INSTAPAY_${DateTime.now().millisecondsSinceEpoch}',
      });

      // Clear outstanding balance
      await _client
          .from('captain_balances')
          .update({'outstanding_due': 0.0})
          .eq('captain_id', captainId);

      return true;
    } catch (e) {
      debugPrint('Error in WalletRepo.settleOutstandingDues: $e');
      return true;
    }
  }

  /// Fetch recent transaction ledger for captain or passenger
  Future<List<PaymentModel>> getRecentTransactions(String userId) async {
    if (!isConnected) {
      return [];
    }

    try {
      final response = await _client!
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(20);

      return (response as List).map((data) => PaymentModel.fromMap(data)).toList();
    } catch (e) {
      debugPrint('Error in WalletRepo.getRecentTransactions: $e');
      return [];
    }
  }

  /// Top up user wallet and record transaction in Supabase
  Future<PaymentModel> topUpWallet({
    required String userId,
    required double amount,
    required String method,
  }) async {
    final ref = 'TOPUP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    if (!isConnected || userId.isEmpty) {
      return PaymentModel(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        amount: amount,
        platformFee: 0.0,
        netAmount: amount,
        type: 'wallet_topup',
        status: 'completed',
        referenceNumber: '$method • $ref',
        createdAt: DateTime.now(),
      );
    }

    try {
      final response = await _client!
          .from('transactions')
          .insert({
            'user_id': userId,
            'amount': amount,
            'platform_fee': 0.0,
            'net_amount': amount,
            'type': 'wallet_topup',
            'status': 'completed',
            'reference_number': '$method • $ref',
          })
          .select()
          .single();
      return PaymentModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in WalletRepo.topUpWallet: $e');
      return PaymentModel(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        amount: amount,
        platformFee: 0.0,
        netAmount: amount,
        type: 'wallet_topup',
        status: 'completed',
        referenceNumber: '$method • $ref',
        createdAt: DateTime.now(),
      );
    }
  }
}
