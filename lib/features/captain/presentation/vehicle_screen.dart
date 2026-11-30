import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../data/vehicle_model.dart';
import '../logic/vehicle_cubit.dart';
import '../logic/vehicle_state.dart';

/// Screen: 07 & 08 — Vehicle Profile (عربيتي)
/// Figma node id: `21:4777`
class VehicleScreen extends StatelessWidget {
  final VehicleCubit? cubit;
  final VehicleModel? initialVehicle;

  const VehicleScreen({
    super.key,
    this.cubit,
    this.initialVehicle,
  });

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _VehicleView(),
      );
    }
    return BlocProvider(
      create: (_) => VehicleCubit(initialVehicle: initialVehicle),
      child: const _VehicleView(),
    );
  }
}

class _VehicleView extends StatelessWidget {
  const _VehicleView();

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
                context.go(AppRoutes.profile);
              }
            },
          ),
          centerTitle: true,
          title: const Text(
            'بيانات عربيتي',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_note_rounded, color: AppColors.brandIndigo, size: 26),
              tooltip: 'تعديل البيانات',
              onPressed: () => _showEditDialog(context),
            ),
          ],
        ),
        body: BlocConsumer<VehicleCubit, VehicleState>(
          listener: (context, state) {
            if (state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message!, style: const TextStyle(fontFamily: 'Cairo')),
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
                  // 1. Vehicle Hero Showcase Card
                  _buildVehicleHeroCard(context, state),

                  const SizedBox(height: 16),

                  // 2. Egyptian Standard License Plate Graphic Component
                  _buildEgyptianLicensePlate(state),

                  const SizedBox(height: 16),

                  // 3. Core Vehicle Specifications
                  _buildVehicleSpecsCard(state),

                  const SizedBox(height: 16),

                  // 4. Vehicle Comfort Preferences
                  _buildComfortPreferencesCard(context, state),

                  const SizedBox(height: 16),

                  // 5. Official Documents & Expiry Status
                  _buildInspectionStatusCard(state),

                  const SizedBox(height: 24),

                  // 6. Action Button
                  ElevatedButton.icon(
                    onPressed: () => context.push(AppRoutes.captainVerification),
                    icon: const Icon(Icons.document_scanner_rounded, size: 20, color: Colors.white),
                    label: const Text(
                      'مراجعة رخصة تسيير المركبة والأوراق',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandIndigo,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // 1. Hero Card
  Widget _buildVehicleHeroCard(BuildContext context, VehicleState state) {
    return Container(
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
      child: Column(
        children: [
          // Top Verification Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFF0FDF4),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(bottom: BorderSide(color: Color(0xFFBBF7D0))),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.verified_rounded, size: 16, color: AppColors.success),
                SizedBox(width: 6),
                Text(
                  'مركبة معتمدة ومفحوصة بواسطة سِكّة ✓',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF166534),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Vehicle Icon Showcase
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.brandIndigoLight.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(Icons.directions_car_filled_rounded, size: 50, color: AppColors.brandIndigo),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${state.manufacturer} ${state.modelName}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'موديل ${state.year} • ${state.color}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                // Capacity & Comfort Pills
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildFeatureChip(
                      icon: Icons.airline_seat_recline_normal_rounded,
                      label: '${state.capacity} مقاعد للركاب',
                    ),
                    const SizedBox(width: 8),
                    _buildFeatureChip(
                      icon: Icons.ac_unit_rounded,
                      label: state.hasAc ? 'تكييف عالي الكفاءة' : 'بدون تكييف',
                      color: state.hasAc ? const Color(0xFF0284C7) : AppColors.textSecondary,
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

  Widget _buildFeatureChip({
    required IconData icon,
    required String label,
    Color color = AppColors.brandIndigo,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // 2. Egyptian Standard License Plate Graphic Component
  Widget _buildEgyptianLicensePlate(VehicleState state) {
    return Center(
      child: Container(
        width: 220,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black87, width: 2.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top Egyptian Plate Header
            Container(
              height: 24,
              color: const Color(0xFF0284C7),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    'مــصــر',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'EGYPT',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            // Bottom Plate Numbers & Letters
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        state.plateLetters,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                  ),
                  Container(width: 2, color: Colors.black87),
                  Expanded(
                    child: Center(
                      child: Text(
                        state.plateNumbers,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Core Vehicle Specifications
  Widget _buildVehicleSpecsCard(VehicleState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'المواصفات الفنية المعتمدة',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildSpecRow('الماركة والموديل', '${state.manufacturer} ${state.modelName}'),
          const Divider(height: 16, color: AppColors.border),
          _buildSpecRow('سنة الصنع', state.year),
          const Divider(height: 16, color: AppColors.border),
          _buildSpecRow('اللون المعتمد', state.color),
          const Divider(height: 16, color: AppColors.border),
          _buildSpecRow('فئة الراحة', 'Comfort Plus (مكيفة بالكامل)'),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // 4. Vehicle Comfort Preferences
  Widget _buildComfortPreferencesCard(BuildContext context, VehicleState state) {
    return Material(
      color: AppColors.surfaceDefault,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'إعدادات الراحة للرحلات المشتركة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: state.hasAc,
              activeTrackColor: AppColors.brandIndigo,
              title: const Text(
                'تشغيل التكييف أثناء الرحلة',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'يزيد من تقييمك وإقبال الركاب على حجز مقاعد رحلتك',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.textSecondary),
              ),
              onChanged: (val) => context.read<VehicleCubit>().updateAc(val),
            ),
            const Divider(height: 1, color: AppColors.border),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: state.isSmokingAllowed,
              activeTrackColor: AppColors.brandIndigo,
              title: const Text(
                'السماح بالتدخين داخل السيارة',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'تنصح منصة سِكّة بمنع التدخين لضمان راحة جميع الركاب',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.textSecondary),
              ),
              onChanged: (val) => context.read<VehicleCubit>().updateSmoking(val),
            ),
          ],
        ),
      ),
    );
  }

  // 5. Inspection Status Card
  Widget _buildInspectionStatusCard(VehicleState state) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFFE0E7FF),
            child: Icon(Icons.shield_outlined, color: AppColors.brandIndigo, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'فحص الأمان الفني لسِكّة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'سارٍ حتى ${state.inspectionExpiry} • فحص دوري مجاني معتمد',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    final state = context.read<VehicleCubit>().state;
    final manufacturerCtrl = TextEditingController(text: state.manufacturer);
    final modelCtrl = TextEditingController(text: state.modelName);
    final colorCtrl = TextEditingController(text: state.color);
    final lettersCtrl = TextEditingController(text: state.plateLetters);
    final numbersCtrl = TextEditingController(text: state.plateNumbers);

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('تعديل بيانات المركبة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: manufacturerCtrl,
                  decoration: const InputDecoration(labelText: 'الشركة المصنعة (تويوتا، هيونداي...)'),
                ),
                TextField(
                  controller: modelCtrl,
                  decoration: const InputDecoration(labelText: 'الموديل (كورولا، إلنترا...)'),
                ),
                TextField(
                  controller: colorCtrl,
                  decoration: const InputDecoration(labelText: 'اللون'),
                ),
                TextField(
                  controller: lettersCtrl,
                  decoration: const InputDecoration(labelText: 'حروف اللوحة (مثال: س ق ل)'),
                ),
                TextField(
                  controller: numbersCtrl,
                  decoration: const InputDecoration(labelText: 'أرقام اللوحة (مثال: ٧ ٤ ٢)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.read<VehicleCubit>().updateVehicleDetails(
                  manufacturer: manufacturerCtrl.text,
                  modelName: modelCtrl.text,
                  color: colorCtrl.text,
                  plateLetters: lettersCtrl.text,
                  plateNumbers: numbersCtrl.text,
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandIndigo),
              child: const Text('حفظ', style: TextStyle(fontFamily: 'Cairo', color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
