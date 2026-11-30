import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../logic/wallet_cubit.dart';
import '../logic/wallet_state.dart';

/// Screen: 01 & 02 — Payment & Checkout / Wallet (طريقة الدفع والمحفظة)
/// Figma node id: `21:3847`
class WalletScreen extends StatelessWidget {
  final WalletCubit? cubit;

  const WalletScreen({super.key, this.cubit});

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _WalletView(),
      );
    }
    return BlocProvider(
      create: (_) => WalletCubit(),
      child: const _WalletView(),
    );
  }
}

class _WalletView extends StatelessWidget {
  const _WalletView();

  String _formatArabicDigits(String input) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return input.split('').map((char) {
      final index = int.tryParse(char);
      return index != null ? arabicDigits[index] : char;
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.surfaceSoft,
        appBar: AppBar(
          backgroundColor: AppColors.surfaceDefault,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textPrimary, size: 20),
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.passengerHome);
              }
            },
          ),
          centerTitle: true,
          title: const Text(
            'المحفظة وطرق الدفع',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: BlocConsumer<WalletCubit, WalletState>(
          listener: (context, state) {
            if (state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.message!,
                    style: const TextStyle(fontFamily: 'Cairo'),
                  ),
                  duration: const Duration(seconds: 3),
                  backgroundColor: AppColors.success,
                ),
              );
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Master Balance Card
                  _buildBalanceMasterCard(context, state),

                  const SizedBox(height: 16),

                  // 2. Provider-Neutral Payment Method Selection
                  _buildPaymentMethodsSection(context, state),

                  const SizedBox(height: 16),

                  // 3. Platform Fair Commission Guarantee Card
                  _buildCommissionGuaranteeCard(),

                  const SizedBox(height: 16),

                  // 4. Transaction Ledger & History
                  _buildTransactionHistory(context, state),

                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // 1. Balance Master Card
  Widget _buildBalanceMasterCard(BuildContext context, WalletState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.brandIndigo, AppColors.brandIndigoDeep],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x254F46E5),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'رصيد محفظة سِكّة',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'آمن ومشفر',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '${_formatArabicDigits(state.balance.toStringAsFixed(2))} ج.م',
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showTopUpModal(context),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: AppColors.brandIndigo),
                  label: const Text(
                    'شحن المحفظة',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandIndigo,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('التحويل متاح بين مستخدمي سِكّة عبر رقم الهاتف المسجل.', style: TextStyle(fontFamily: 'Cairo')),
                      ),
                    );
                  },
                  icon: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                  label: const Text(
                    'تحويل لصديق',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white70),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Provider-Neutral Payment Method Selection
  Widget _buildPaymentMethodsSection(BuildContext context, WalletState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'طريقة الدفع الافتراضية للرحلات',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceDefault,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _buildPaymentOption(
                context: context,
                type: PaymentMethodType.cash,
                isSelected: state.selectedPaymentMethod == PaymentMethodType.cash,
                icon: Icons.payments_outlined,
                title: 'كاش مباشرة للكابتن',
                subtitle: 'ادفع نقداً عند الوصول - الخيار الأكثر مرونة في مصر',
                badgeText: 'مفضل للركاب',
              ),
              const Divider(height: 1, indent: 56, color: AppColors.border),
              _buildPaymentOption(
                context: context,
                type: PaymentMethodType.wallet,
                isSelected: state.selectedPaymentMethod == PaymentMethodType.wallet,
                icon: Icons.account_balance_wallet_outlined,
                title: 'رصيد محفظة سِكّة',
                subtitle: 'خصم تلقائي فوري وسلس بدون الحاجة لفكة',
                badgeText: '${_formatArabicDigits(state.balance.toInt().toString())} ج.م متاح',
              ),
              const Divider(height: 1, indent: 56, color: AppColors.border),
              _buildPaymentOption(
                context: context,
                type: PaymentMethodType.instapay,
                isSelected: state.selectedPaymentMethod == PaymentMethodType.instapay,
                icon: Icons.flash_on_rounded,
                title: 'إنستاباي InstaPay',
                subtitle: 'تحويل لحظي مباشر لحساب الكابتن أو سِكّة',
              ),
              const Divider(height: 1, indent: 56, color: AppColors.border),
              _buildPaymentOption(
                context: context,
                type: PaymentMethodType.vodafone,
                isSelected: state.selectedPaymentMethod == PaymentMethodType.vodafone,
                icon: Icons.phone_android_rounded,
                title: 'المحافظ الإلكترونية الذكية',
                subtitle: 'فودافون كاش، أورنج كاش، اتصالات، وي باي',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required BuildContext context,
    required PaymentMethodType type,
    required bool isSelected,
    required IconData icon,
    required String title,
    required String subtitle,
    String? badgeText,
  }) {
    return InkWell(
      onTap: () => context.read<WalletCubit>().selectPaymentMethod(type),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.brandIndigo.withValues(alpha: 0.1) : AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isSelected ? AppColors.brandIndigo : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (badgeText != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.brandIndigoLight.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badgeText,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.brandIndigo,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.brandIndigo : AppColors.divider,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // 3. Platform Fair Commission Guarantee Card
  Widget _buildCommissionGuaranteeCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_outlined, color: AppColors.success, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ضمان عمولة سِكّة العادلة (١٠٪ فقط)',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF166534),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'عمولة منصة سِكّة ثابتة ١٠٪ فقط من قيمة كل رحلة لضمان استدامة السيرفرات والأمان. لا توجد أي زيادات مفاجئة في وقت الذروة (Surge Pricing).',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: Color(0xFF15803D),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 4. Transaction History
  Widget _buildTransactionHistory(BuildContext context, WalletState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'سجل المعاملات والمدفوعات',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceDefault,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: state.transactions.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'لا توجد معاملات مسجلة حتى الآن.',
                      style: TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.transactions.length,
                  separatorBuilder: (_, index) => const Divider(height: 1, indent: 56, color: AppColors.border),
                  itemBuilder: (context, index) {
                    final tx = state.transactions[index];
                    final isTopUp = tx.type == 'wallet_topup';

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: isTopUp
                                ? AppColors.success.withValues(alpha: 0.12)
                                : const Color(0xFFFEE2E2),
                            child: Icon(
                              isTopUp ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                              color: isTopUp ? AppColors.success : AppColors.error,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isTopUp ? 'شحن رصيد المحفظة' : 'دفع قيمة رحلة سِكّة',
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'رقم مرجعي: ${tx.referenceNumber ?? tx.id}',
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${isTopUp ? '+' : '-'}${_formatArabicDigits(tx.amount.toInt().toString())} ج.م',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isTopUp ? AppColors.success : AppColors.textPrimary,
                                ),
                              ),
                              const Text(
                                'ناجحة ✓',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 10,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showTopUpModal(BuildContext context) {
    double selectedAmount = 100.0;
    String selectedMethod = 'إنستاباي InstaPay';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              top: 20,
              left: 20,
              right: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'شحن محفظة سِكّة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'اختر المبلغ المراد شحنه:',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [50.0, 100.0, 200.0, 500.0].map((amt) {
                    final isSel = selectedAmount == amt;
                    return InkWell(
                      onTap: () => setModalState(() => selectedAmount = amt),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSel ? AppColors.brandIndigo : AppColors.surfaceSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSel ? AppColors.brandIndigo : AppColors.border,
                          ),
                        ),
                        child: Text(
                          '${_formatArabicDigits(amt.toInt().toString())} ج.م',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSel ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'اختر وسيلة الدفع للشحن:',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.flash_on_rounded, color: AppColors.brandIndigo),
                  title: const Text('إنستاباي InstaPay (تحويل لحظي مجاني)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                  trailing: selectedMethod.contains('إنستاباي') ? const Icon(Icons.check_circle_rounded, color: AppColors.brandIndigo) : null,
                  onTap: () => setModalState(() => selectedMethod = 'إنستاباي InstaPay'),
                ),
                ListTile(
                  leading: const Icon(Icons.phone_android_rounded, color: Color(0xFFE11D48)),
                  title: const Text('فودافون كاش ومحافظ المحمول', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                  trailing: selectedMethod.contains('فودافون') ? const Icon(Icons.check_circle_rounded, color: AppColors.brandIndigo) : null,
                  onTap: () => setModalState(() => selectedMethod = 'فودافون كاش'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.read<WalletCubit>().topUpWallet(selectedAmount, selectedMethod);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandIndigo,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'تأكيد شحن ${_formatArabicDigits(selectedAmount.toInt().toString())} ج.م',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
