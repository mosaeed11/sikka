import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../rides/data/ride_model.dart';
import '../logic/rate_cubit.dart';
import '../logic/rate_state.dart';

/// Screen: 04 — Ride Receipt & Rating (إيصال الرحلة وتقييم التجربة)
/// Figma node id: `21:3666`
class RateScreen extends StatelessWidget {
  final RideModel? ride;
  final RateCubit? cubit;

  const RateScreen({
    super.key,
    this.ride,
    this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const _RateView(),
      );
    }
    return BlocProvider(
      create: (_) => RateCubit(initialRide: ride),
      child: const _RateView(),
    );
  }
}

class _RateView extends StatefulWidget {
  const _RateView();

  @override
  State<_RateView> createState() => _RateViewState();
}

class _RateViewState extends State<_RateView> {
  final TextEditingController _commentController = TextEditingController();

  static const List<String> _complimentTags = [
    'سواقة ممتازة وهادية',
    'التزام دقيق بالمواعيد',
    'سيارة نظيفة ومكيفة',
    'أخلاق عالية ومحترم',
    'مسار مباشر وسريع',
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  String _formatArabicDigits(String input) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return input.split('').map((char) {
      final index = int.tryParse(char);
      return index != null ? arabicDigits[index] : char;
    }).join();
  }

  String _getRatingLabel(int stars) {
    switch (stars) {
      case 5:
        return 'تجربة ممتازة جداً 🌟';
      case 4:
        return 'رحلة جيدة جداً 👍';
      case 3:
        return 'رحلة مقبولة';
      case 2:
        return 'تحتاج لتحسين ⚠️';
      case 1:
        return 'تجربة غير مرضية';
      default:
        return '';
    }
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
            icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary, size: 22),
            onPressed: () => context.go(AppRoutes.passengerHome),
          ),
          centerTitle: true,
          title: const Text(
            'إيصال الرحلة والتقييم',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: BlocConsumer<RateCubit, RateState>(
          listener: (context, state) {
            if (state.isSubmitted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.message ?? 'تم تسجيل تقييمك بنجاح!',
                    style: const TextStyle(fontFamily: 'Cairo'),
                  ),
                  duration: const Duration(seconds: 2),
                  backgroundColor: AppColors.success,
                ),
              );
              Future.delayed(const Duration(milliseconds: 600), () {
                if (context.mounted) {
                  context.go(AppRoutes.passengerHome);
                }
              });
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Celebration Banner
                  _buildCelebrationBanner(),

                  const SizedBox(height: 14),

                  // 2. Digital Ticket Receipt Card
                  _buildTicketReceiptCard(context, state),

                  const SizedBox(height: 16),

                  // 3. Interactive Rating & Review Section
                  _buildRatingSection(context, state),

                  const SizedBox(height: 24),

                  // 4. Submit Button
                  ElevatedButton(
                    onPressed: state.isLoading
                        ? null
                        : () {
                            context.read<RateCubit>().setComment(_commentController.text);
                            context.read<RateCubit>().submitRating();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandIndigo,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: state.isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_rounded, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'إرسال التقييم والعودة للرئيسية',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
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

  // 1. Celebration Banner
  Widget _buildCelebrationBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFFDCFCE7),
            child: Icon(Icons.verified_rounded, color: AppColors.success, size: 24),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'حمد الله على سلامتك! 🎉',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF166534),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'وصلت لوجهتك بسلام مع كابتن سِكّة.',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: Color(0xFF15803D),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 2. Digital Ticket Receipt Card
  Widget _buildTicketReceiptCard(BuildContext context, RateState state) {
    final fare = state.ride.seatPrice;
    final platformFee = fare * 0.10; // 10% Sikka commission
    final baseFare = fare - platformFee;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(18),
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
          // Receipt Top Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.receipt_long_rounded, color: AppColors.brandIndigo, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'إيصال رحلة إلكتروني معتمد',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Text(
                  'رقم: SIKKA-REC-${state.ride.id.hashCode.abs().toString().padLeft(5, '0').substring(0, 5)}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Route Spine Nodes
                Row(
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.circle, size: 10, color: AppColors.success),
                        Container(width: 2, height: 26, color: AppColors.border),
                        const Icon(Icons.location_on, size: 14, color: AppColors.error),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.ride.pickupTitle,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            state.ride.dropoffTitle,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 14),

                // Captain Row
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.brandIndigoLight,
                      child: Text(
                        state.ride.captainName.isNotEmpty ? state.ride.captainName.substring(0, 1) : 'س',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.brandIndigo,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.ride.captainName,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            state.ride.carModel.isNotEmpty
                                ? '${state.ride.carModel}${state.ride.carColor.isNotEmpty ? ' ${state.ride.carColor}' : ''}${state.ride.carPlate.isNotEmpty ? ' • ${state.ride.carPlate}' : ''}'
                                : 'سيارة الكابتن المعتمدة',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'كاش مدفوع ✓',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 12),

                // Financial Breakdown
                _buildReceiptRow(
                  'أجرة المشوار (مقعد واحد)',
                  '${_formatArabicDigits(baseFare.toStringAsFixed(1))} ج.م',
                  isBold: false,
                ),
                const SizedBox(height: 6),
                _buildReceiptRow(
                  'عمولة منصة سِكّة (١٠٪ ثابتة)',
                  '${_formatArabicDigits(platformFee.toStringAsFixed(1))} ج.م',
                  isBold: false,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: _buildReceiptRow(
                    'إجمالي المبلغ المستحق',
                    '${_formatArabicDigits(fare.toStringAsFixed(0))} ج.م',
                    isBold: true,
                    highlightColor: AppColors.brandIndigo,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(
    String label,
    String value, {
    required bool isBold,
    Color? highlightColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: isBold ? 14 : 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: highlightColor ?? (isBold ? AppColors.textPrimary : AppColors.textSecondary),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: isBold ? 15 : 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: highlightColor ?? (isBold ? AppColors.textPrimary : AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  // 3. Interactive Rating & Review Section
  Widget _buildRatingSection(BuildContext context, RateState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Text(
            'قيم تجربة الرحلة مع الكابتن',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _getRatingLabel(state.rating),
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFFD97706),
            ),
          ),
          const SizedBox(height: 12),

          // 5 Stars Row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starIndex = index + 1;
              final isFilled = starIndex <= state.rating;

              return IconButton(
                onPressed: () => context.read<RateCubit>().setRating(starIndex),
                icon: Icon(
                  isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: isFilled ? const Color(0xFFF59E0B) : AppColors.border,
                  size: 38,
                ),
              );
            }),
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),

          // Quick compliment tags
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'ما أكثر ما أعجبك في الرحلة؟',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _complimentTags.map((tag) {
              final isSelected = state.selectedTags.contains(tag);
              return FilterChip(
                label: Text(
                  tag,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                selected: isSelected,
                selectedColor: AppColors.brandIndigo,
                backgroundColor: AppColors.surfaceSoft,
                checkmarkColor: Colors.white,
                onSelected: (_) => context.read<RateCubit>().toggleTag(tag),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: isSelected ? AppColors.brandIndigo : AppColors.border,
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 14),

          // Comment Text Box
          TextField(
            controller: _commentController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'اكتب كلمة طيبة أو ملاحظة للكابتن (اختياري)...',
              hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.surfaceSoft,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
          ),
        ],
      ),
    );
  }
}
