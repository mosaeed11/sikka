import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../auth/data/user_model.dart';
import '../logic/profile_cubit.dart';
import '../logic/profile_state.dart';
import 'widgets/captain_verification_dialog.dart';

/// Screen: 01 & 05 — User Profile & Role (حسابي)
/// Figma node id: `21:4465`
class ProfileScreen extends StatelessWidget {
  final ProfileCubit? cubit;
  final UserModel? initialUser;

  const ProfileScreen({
    super.key,
    this.cubit,
    this.initialUser,
  });

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _ProfileView(),
      );
    }
    return BlocProvider(
      create: (_) => ProfileCubit(initialUser: initialUser),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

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
            'حسابي',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: AppColors.textPrimary, size: 22),
              tooltip: 'الإعدادات',
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
        body: BlocConsumer<ProfileCubit, ProfileState>(
          listener: (context, state) {
            if (state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.message!,
                    style: const TextStyle(fontFamily: 'Cairo'),
                  ),
                  duration: const Duration(seconds: 2),
                  backgroundColor: AppColors.brandIndigo,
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
                  // 1. Top User Profile Master Card
                  _buildMasterProfileCard(context, state),

                  const SizedBox(height: 12),

                  // 2. Role Switcher Pill Control
                  _buildRoleSwitcher(context, state),

                  // 3. Dynamic Captain Alert (if Captain Mode is active)
                  if (state.isCaptainMode) ...[
                    const SizedBox(height: 12),
                    _buildCaptainAlert(),
                  ],

                  const SizedBox(height: 12),

                  // 4. Performance Pulse Strip (Rides, Commitment, Cancellations)
                  _buildPerformanceStrip(context, state),

                  const SizedBox(height: 16),

                  // 5. Group 1: Personal Data & Security
                  _buildSectionHeader('الحساب والأمان'),
                  _buildItemGroup([
                    _buildActionItem(
                      icon: Icons.person_outline_rounded,
                      title: 'تعديل البيانات الشخصية',
                      subtitle: state.user.fullName,
                      onTap: () => _showEditProfileDialog(context, state),
                    ),
                    _buildActionItem(
                      icon: Icons.verified_user_outlined,
                      title: 'توثيق الحساب بالرقم القومي',
                      subtitle: 'تم التحقق ✓',
                      isVerified: true,
                      onTap: () => context.push(AppRoutes.captainVerification),
                    ),
                  ]),

                  const SizedBox(height: 16),

                  // 6. Group 2: Vehicle & Captain Details (Always visible or highlighted in Captain mode)
                  _buildSectionHeader('بيانات العربية والتوثيق للكابتن'),
                  _buildItemGroup([
                    _buildActionItem(
                      icon: Icons.directions_car_filled_outlined,
                      title: 'عربيتي (بيانات وفحص المركبة)',
                      subtitle: state.vehicle != null && state.vehicle!.vehicleModel.isNotEmpty
                          ? '${state.vehicle!.vehicleModel}${state.vehicle!.licensePlate.isNotEmpty ? ' • ${state.vehicle!.licensePlate}' : ''}'
                          : 'لم يتم تسجيل مركبة بعد',
                      onTap: () => context.push(AppRoutes.captainVehicle),
                    ),
                    _buildActionItem(
                      icon: Icons.document_scanner_outlined,
                      title: 'حالة التحقق ورخصة القيادة',
                      subtitle: (state.isVerified || state.user.isCaptainVerified)
                          ? 'مستندات موثقة وسارية ✓'
                          : 'قيد المراجعة أو غير مكتملة',
                      onTap: () => context.push(AppRoutes.captainVerification),
                    ),
                    if (state.isCaptainMode)
                      _buildActionItem(
                        icon: Icons.monetization_on_outlined,
                        title: 'أرباح الكابتن والمستحقات',
                        subtitle: 'عرض إجمالي الدخل ونسبة سِكّة',
                        onTap: () => context.push(AppRoutes.captainEarnings),
                      ),
                  ]),

                  const SizedBox(height: 16),

                  // 7. Group 3: Rides & Wallet
                  _buildSectionHeader('الرحلات والمالية'),
                  _buildItemGroup([
                    _buildActionItem(
                      icon: Icons.history_rounded,
                      title: 'سجل رحلاتي',
                      subtitle: 'عرض الرحلات السابقة والمجدولة',
                      onTap: () => context.push(AppRoutes.myRides),
                    ),
                    _buildActionItem(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'المحفظة وطرق الدفع',
                      subtitle: 'فودافون كاش، إنستاباي، ورصيد سِكّة',
                      onTap: () => context.push(AppRoutes.wallet),
                    ),
                  ]),

                  const SizedBox(height: 16),

                  // 8. Group 4: App & Settings
                  _buildSectionHeader('التطبيق والإعدادات'),
                  _buildItemGroup([
                    _buildActionItem(
                      icon: Icons.notifications_none_rounded,
                      title: 'الإشعارات وتنبيهات السِكّة',
                      subtitle: 'تخصيص تنبيهات الرحلات المباشرة',
                      onTap: () => context.push(AppRoutes.notifications),
                    ),
                    _buildActionItem(
                      icon: Icons.tune_rounded,
                      title: 'إعدادات التطبيق والمظهر',
                      subtitle: 'المظهر، اللغة، الخصوصية',
                      onTap: () => context.push(AppRoutes.settings),
                    ),
                    _buildActionItem(
                      icon: Icons.headset_mic_outlined,
                      title: 'المساعدة والدعم الفني',
                      subtitle: 'فريق سِكّة متاح لمساعدتك على مدار الساعة',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'الدعم الفني: تواصل معنا عبر البريد support@sikka.app',
                              style: TextStyle(fontFamily: 'Cairo'),
                            ),
                          ),
                        );
                      },
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // 9. Logout Destructive Action
                  _buildLogoutButton(context),

                  const SizedBox(height: 24),

                  // 10. SIKKA Cultural Brand Ethos Tagline
                  _buildCulturalFooter(),

                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // 1. Master Profile Card
  Widget _buildMasterProfileCard(BuildContext context, ProfileState state) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar with camera update badge
          Stack(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.brandIndigoLight,
                child: Text(
                  state.user.fullName.isNotEmpty
                      ? state.user.fullName.substring(0, 1)
                      : 'س',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brandIndigo,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.brandIndigo,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.camera_alt_rounded, size: 12, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          // User Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        state.user.fullName,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_rounded, size: 12, color: AppColors.success),
                          SizedBox(width: 2),
                          Text(
                            'موثق',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  _formatArabicDigits(
                    (state.user.phone != null && state.user.phone!.isNotEmpty)
                        ? state.user.phone!
                        : 'غير مسجل',
                  ),
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 4),
                    Text(
                      '${_formatArabicDigits(state.user.rating.toStringAsFixed(1))} ★',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 2. Role Switcher Control
  Widget _buildRoleSwitcher(BuildContext context, ProfileState state) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                if (state.isCaptainMode) {
                  context.read<ProfileCubit>().toggleRole();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: !state.isCaptainMode ? AppColors.brandIndigo : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: !state.isCaptainMode ? Colors.white : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'وضع الراكب',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: !state.isCaptainMode ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () async {
                if (!state.isCaptainMode) {
                  final isVerified = await context.read<ProfileCubit>().checkCaptainVerified();
                  if (!isVerified) {
                    if (context.mounted) {
                      showCaptainNotVerifiedDialog(
                        context,
                        onProceed: () {
                          if (context.mounted) {
                            context.read<ProfileCubit>().toggleRole(force: true);
                          }
                        },
                      );
                    }
                  } else {
                    if (context.mounted) {
                      context.read<ProfileCubit>().toggleRole(force: true);
                    }
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: state.isCaptainMode ? AppColors.brandIndigoDeep : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.directions_car_rounded,
                      size: 18,
                      color: state.isCaptainMode ? Colors.white : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'وضع الكابتن',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: state.isCaptainMode ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 3. Dynamic Captain Alert
  Widget _buildCaptainAlert() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.brandIndigoLight),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.brandIndigo, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'أنت الآن في وضع الكابتن: بيانات عربيتك جاهزة للاستقبال والرحلات النشطة مفعلة.',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                color: AppColors.brandIndigoDark,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 4. Performance Pulse Strip
  Widget _buildPerformanceStrip(BuildContext context, ProfileState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildPulseMetric(
              title: 'إجمالي الرحلات',
              value: _formatArabicDigits(state.user.totalRides.toString()),
              color: AppColors.brandIndigo,
              icon: Icons.alt_route_rounded,
            ),
          ),
          Container(width: 1, height: 36, color: AppColors.border),
          Expanded(
            child: _buildPulseMetric(
              title: 'معدل الالتزام',
              value: '${_formatArabicDigits(state.commitmentRate.toString())}٪',
              color: AppColors.success,
              icon: Icons.thumb_up_alt_outlined,
            ),
          ),
          Container(width: 1, height: 36, color: AppColors.border),
          Expanded(
            child: _buildPulseMetric(
              title: 'عدد الإلغاءات',
              value: _formatArabicDigits(state.cancellationsCount.toString()),
              color: state.cancellationsCount > 2 ? AppColors.error : AppColors.textSecondary,
              icon: Icons.cancel_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulseMetric({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildItemGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isVerified = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: AppColors.brandIndigo),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      color: isVerified ? AppColors.success : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: AppColors.divider),
          ],
        ),
      ),
    );
  }

  // 9. Logout Button
  Widget _buildLogoutButton(BuildContext context) {
    return OutlinedButton(
      onPressed: () => _showLogoutDialog(context),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.error,
        side: const BorderSide(color: AppColors.error, width: 1.2),
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.logout_rounded, size: 18),
          SizedBox(width: 8),
          Text(
            'تسجيل الخروج',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // 10. SIKKA Cultural Brand Ethos Tagline
  Widget _buildCulturalFooter() {
    return const Column(
      children: [
        Text(
          'سِكّة • عربيتنا لبعض وطريقنا واحد في مصر',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(height: 2),
        Text(
          'الإصدار 1.0.0 (SIKKA Civic Transport)',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 10,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  void _showEditProfileDialog(BuildContext context, ProfileState state) {
    final nameController = TextEditingController(text: state.user.fullName);
    final phoneController = TextEditingController(text: state.user.phone ?? '');
    String? localError;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text(
              'تعديل البيانات الشخصية',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('الاسم بالكامل', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'الاسم ثلاثي',
                      filled: true,
                      fillColor: AppColors.surfaceSoft,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  const Text('رقم الموبايل المصري', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: '01012345678',
                      filled: true,
                      fillColor: AppColors.surfaceSoft,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
                  ),
                  if (localError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      localError!,
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.error),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  final phone = phoneController.text.trim();
                  if (name.isEmpty) {
                    setDialogState(() => localError = 'يرجى إدخال الاسم');
                    return;
                  }
                  if (phone.isNotEmpty && !Validators.isValidEgyptianPhone(phone)) {
                    setDialogState(() => localError = 'رقم الهاتف غير صحيح. يجب أن يبدأ بـ 010 أو 011 أو 012 أو 015');
                    return;
                  }
                  Navigator.of(dialogCtx).pop();
                  context.read<ProfileCubit>().updateProfile(
                    fullName: name,
                    phone: phone.isNotEmpty ? phone : null,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandIndigo,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('حفظ', style: TextStyle(fontFamily: 'Cairo', color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'تأكيد تسجيل الخروج',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'هل أنت متأكد من رغبتك في تسجيل الخروج من سِكّة؟',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                context.read<ProfileCubit>().logout();
                context.go(AppRoutes.login);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('خروج', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
