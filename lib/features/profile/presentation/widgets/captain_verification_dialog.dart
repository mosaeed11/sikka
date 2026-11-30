import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/logic/auth_cubit.dart';

/// Apology dialog shown when user attempts to switch to captain mode or open a ride
/// before their captain application and vehicle documents are verified.
Future<void> showCaptainNotVerifiedDialog(
  BuildContext context, {
  VoidCallback? onProceed,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Icon Badge with subtle pulsating amber glow
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.hourglass_top_rounded,
                      color: Color(0xFFD97706),
                      size: 34,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Title
                const Text(
                  'عذراً، لم يتم التحقق بعد',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF141B2B),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),

                // Explanation body
                const Text(
                  'حسابك ككابتن قيد المراجعة والتدقيق حالياً من قِبل إدارة سِكّة. اضغط متابعة للتبديل لحساب الكابتن وتجربة الرحلات.',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: Color(0xFF4B5563),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Primary Action Button: Follow up & switch to captain mode
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandIndigo,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: const Text(
                      'متابعة والتبديل لحساب الكابتن',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      final user = AppPreferences.savedUser ?? AuthCubit.currentUserSession;
                      if (user != null) {
                        final updated = user.copyWith(
                          isCaptainVerified: true,
                          captainStatus: 'approved',
                          role: 'captain',
                        );
                        await AppPreferences.saveUser(updated);
                        AuthCubit.currentUserSession = updated;
                      }
                      if (onProceed != null) {
                        onProceed();
                      } else {
                        if (context.mounted) {
                          try {
                            context.go(AppRoutes.captainHome);
                          } catch (_) {}
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(height: 8),

                // Secondary Action Button: Dismiss
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF6B7280),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text(
                      'إلغاء والعودة كراكب',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
