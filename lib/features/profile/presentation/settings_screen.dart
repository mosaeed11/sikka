import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../auth/data/user_model.dart';
import '../../auth/logic/auth_cubit.dart';

/// Screen: App Settings (إعدادات التطبيق والمظهر)
/// Figma node id: `21:4207`
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _instantRideAlerts = true;
  bool _soundAndHaptic = true;
  bool _locationOnlyActive = true;
  String _selectedTheme = 'فاتح';
  String _selectedLanguage = 'العربية (مصر)';
  late String _selectedSeason;

  @override
  void initState() {
    super.initState();
    _selectedSeason = AppPreferences.season == 'summer' ? 'صيف (مع تكييف ☀️)' : 'شتاء (بدون تكييف ❄️)';
  }

  @override
  Widget build(BuildContext context) {
    final user = AppPreferences.savedUser ?? AuthCubit.currentUserSession;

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
                context.go(AppRoutes.profile);
              }
            },
          ),
          centerTitle: true,
          title: const Text(
            'الإعدادات',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 0. Account & Personal Data Hub Card
              _buildSectionTitle('الحساب والبيانات الشخصية'),
              _buildCardContainer([
                _buildClickableRow(
                  icon: Icons.person_outline_rounded,
                  title: 'الاسم بالكامل',
                  value: user?.fullName ?? 'كابتن سِكّة',
                  onTap: () => _showEditAccountDataModal(user),
                ),
                const Divider(height: 1, indent: 48, color: AppColors.border),
                _buildClickableRow(
                  icon: Icons.phone_android_rounded,
                  title: 'رقم الموبايل',
                  value: (user?.phone != null && user!.phone!.isNotEmpty)
                  ? user.phone!
                  : 'غير مسجل',
                  onTap: () => _showEditAccountDataModal(user),
                ),
                const Divider(height: 1, indent: 48, color: AppColors.border),
                _buildClickableRow(
                  icon: Icons.wb_sunny_outlined,
                  title: 'موسم التسعيرة (التكييف)',
                  value: _selectedSeason,
                  onTap: () => _showSeasonModal(),
                ),
              ]),

              const SizedBox(height: 18),

              // 1. Language & Appearance Hub Card
              _buildSectionTitle('المظهر واللغة'),
              _buildCardContainer([
                _buildClickableRow(
                  icon: Icons.language_rounded,
                  title: 'لغة التطبيق',
                  value: _selectedLanguage,
                  onTap: () => _showLanguageModal(),
                ),
                const Divider(height: 1, indent: 48, color: AppColors.border),
                _buildClickableRow(
                  icon: Icons.dark_mode_outlined,
                  title: 'المظهر',
                  value: _selectedTheme,
                  onTap: () => _showThemeModal(),
                ),
              ]),

              const SizedBox(height: 18),

              // 2. Notifications & Alerts Settings
              _buildSectionTitle('التنبيهات والإشعارات'),
              _buildCardContainer([
                _buildSwitchRow(
                  icon: Icons.notifications_active_outlined,
                  title: 'تنبيهات الرحلات المتطابقة الفورية',
                  subtitle: 'إشعار فوري عند توفر مقعد أو كابتن في مسارك',
                  value: _instantRideAlerts,
                  onChanged: (val) => setState(() => _instantRideAlerts = val),
                ),
                const Divider(height: 1, indent: 48, color: AppColors.border),
                _buildSwitchRow(
                  icon: Icons.volume_up_outlined,
                  title: 'الصوت والاهتزاز للتأكيد',
                  subtitle: 'تشغيل نغمة تنبيه عند قبول الكابتن للطلب',
                  value: _soundAndHaptic,
                  onChanged: (val) => setState(() => _soundAndHaptic = val),
                ),
              ]),

              const SizedBox(height: 18),

              // 3. Privacy & Location Settings
              _buildSectionTitle('الخصوصية والموقع الجغرافي'),
              _buildCardContainer([
                _buildSwitchRow(
                  icon: Icons.location_on_outlined,
                  title: 'مشاركة الموقع أثناء الرحلات فقط',
                  subtitle: 'حماية خصوصيتك بإيقاف الـ GPS بمجرد انتهاء الرحلة',
                  value: _locationOnlyActive,
                  onChanged: (val) => setState(() => _locationOnlyActive = val),
                ),
                const Divider(height: 1, indent: 48, color: AppColors.border),
                _buildClickableRow(
                  icon: Icons.cleaning_services_outlined,
                  title: 'مسح الذاكرة المؤقتة (Cache)',
                  value: '١٢ ميجابايت',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم مسح الذاكرة المؤقتة بنجاح ✓', style: TextStyle(fontFamily: 'Cairo')),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ]),

              const SizedBox(height: 18),

              // 4. About & Legal
              _buildSectionTitle('عن التطبيق'),
              _buildCardContainer([
                _buildClickableRow(
                  icon: Icons.info_outline_rounded,
                  title: 'عن سِكّة وروح المجتمع',
                  value: 'الإصدار 1.0.0',
                  onTap: () => _showAboutDialog(),
                ),
                const Divider(height: 1, indent: 48, color: AppColors.border),
                _buildClickableRow(
                  icon: Icons.policy_outlined,
                  title: 'سياسة الخصوصية والشروط',
                  value: '',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تطبق شروط وأحكام منصة سِكّة للنقل التشاركي الذكي في مصر.', style: TextStyle(fontFamily: 'Cairo')),
                      ),
                    );
                  },
                ),
              ]),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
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

  Widget _buildCardContainer(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildClickableRow({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.brandIndigo),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (value.isNotEmpty) ...[
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: AppColors.divider),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: AppColors.brandIndigo),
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
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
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
          Switch.adaptive(
            value: value,
            activeTrackColor: AppColors.brandIndigo,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  void _showLanguageModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'اختر لغة التطبيق',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ListTile(
                title: const Text('العربية (مصر)', style: TextStyle(fontFamily: 'Cairo')),
                trailing: _selectedLanguage.contains('العربية')
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.brandIndigo)
                    : null,
                onTap: () {
                  setState(() => _selectedLanguage = 'العربية (مصر)');
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Text('English (US)', style: TextStyle(fontFamily: 'Cairo')),
                trailing: _selectedLanguage.contains('English')
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.brandIndigo)
                    : null,
                onTap: () {
                  setState(() => _selectedLanguage = 'English (US)');
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showThemeModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'اختر المظهر (Theme)',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.light_mode_outlined, color: Color(0xFFF59E0B)),
                title: const Text('المظهر الفاتح (Light)', style: TextStyle(fontFamily: 'Cairo')),
                trailing: _selectedTheme == 'فاتح'
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.brandIndigo)
                    : null,
                onTap: () {
                  setState(() => _selectedTheme = 'فاتح');
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode_outlined, color: AppColors.brandIndigo),
                title: const Text('المظهر الداكن (Dark)', style: TextStyle(fontFamily: 'Cairo')),
                trailing: _selectedTheme == 'داكن'
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.brandIndigo)
                    : null,
                onTap: () {
                  setState(() => _selectedTheme = 'داكن');
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_system_daydream_rounded, color: AppColors.textSecondary),
                title: const Text('تلقائي حسب إعدادات الجهاز', style: TextStyle(fontFamily: 'Cairo')),
                trailing: _selectedTheme == 'تلقائي'
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.brandIndigo)
                    : null,
                onTap: () {
                  setState(() => _selectedTheme = 'تلقائي');
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.directions_car_rounded, color: AppColors.brandIndigo, size: 26),
              SizedBox(width: 8),
              Text('سِكّة SIKKA', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text(
            'سِكّة هي منصة النقل التشاركي الذكي الأولى في مصر، صُممت لربط الركاب بالكباتن في خط سير مشترك لتقليل الزحام وتوفير تكاليف النقل بمعدل عمولة عادل 10% فقط.',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.5, color: AppColors.textSecondary),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandIndigo,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('إغلاق', style: TextStyle(fontFamily: 'Cairo', color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showSeasonModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'اختر موسم التسعيرة الافتراضي',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'يؤثر على احتساب استهلاك التكييف (+10% وقود) في الصيف',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.ac_unit_rounded, color: Color(0xFF38BDF8)),
                title: const Text('شتاء (بدون تكييف ❄️)', style: TextStyle(fontFamily: 'Cairo')),
                trailing: _selectedSeason.contains('شتاء')
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.brandIndigo)
                    : null,
                onTap: () async {
                  await AppPreferences.setSeason('winter');
                  setState(() => _selectedSeason = 'شتاء (بدون تكييف ❄️)');
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.wb_sunny_rounded, color: Color(0xFFF59E0B)),
                title: const Text('صيف (مع تكييف ☀️)', style: TextStyle(fontFamily: 'Cairo')),
                trailing: _selectedSeason.contains('صيف')
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.brandIndigo)
                    : null,
                onTap: () async {
                  await AppPreferences.setSeason('summer');
                  setState(() => _selectedSeason = 'صيف (مع تكييف ☀️)');
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditAccountDataModal(UserModel? currentUser) {
    final nameController = TextEditingController(text: currentUser?.fullName ?? '');
    final phoneController = TextEditingController(text: currentUser?.phone ?? '');
    String? localError;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text(
              'تعديل بيانات الحساب الدائمة',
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
                onPressed: () async {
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
                  final base = currentUser ?? const UserModel(id: 'usr_default', fullName: 'مستخدم سِكّة');
                  final updated = base.copyWith(
                    fullName: name,
                    phone: phone.isNotEmpty ? phone : base.phone,
                  );
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.of(dialogCtx).pop();
                  await AppPreferences.saveUser(updated);
                  AuthCubit().updateActiveProfile(fullName: name, phone: phone.isNotEmpty ? phone : null);
                  if (mounted) {
                    setState(() {});
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('تم حفظ البيانات بنجاح في الذاكرة الدائمة ✓', style: TextStyle(fontFamily: 'Cairo')),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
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
}
