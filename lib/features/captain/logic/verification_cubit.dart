import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../data/captain_repo.dart';
import 'verification_state.dart';

class VerificationCubit extends Cubit<VerificationState> {
  final CaptainRepo _captainRepo;

  VerificationCubit({
    CaptainRepo? captainRepo,
    VerificationState? initialState,
  })  : _captainRepo = captainRepo ?? CaptainRepo(),
        super(initialState ?? const VerificationState()) {
    if (initialState == null) {
      loadVerification();
    }
  }

  /// Load real captain verification status and documents from Supabase
  Future<void> loadVerification({String? captainId}) async {
    final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
    final cid = captainId ?? user?.id ?? SupabaseConfig.currentUserId ?? '';
    final name = user?.fullName ?? 'مستخدم سِكّة';
    final phone = user?.phone ?? '';

    emit(state.copyWith(
      isLoading: true,
      captainName: name,
      nationalIdMasked: phone,
    ));

    if (cid.isEmpty) {
      emit(state.copyWith(isLoading: false));
      return;
    }

    try {
      final vehicle = await _captainRepo.getMyVehicle(cid);
      final isVerified = (user?.isCaptainVerified == true) || (vehicle?.isApproved == true);
      if (isClosed) return;

      final DocumentStatus docStatus;
      if (vehicle == null) {
        docStatus = isVerified ? DocumentStatus.approved : DocumentStatus.pending;
      } else if (vehicle.status == 'approved') {
        docStatus = DocumentStatus.approved;
      } else if (vehicle.status == 'rejected') {
        docStatus = DocumentStatus.rejected;
      } else {
        docStatus = DocumentStatus.pending;
      }

      final docs = vehicle == null
          ? const <VerificationDocItem>[]
          : [
              VerificationDocItem(
                id: 'doc_nid',
                title: 'بطاقة الرقم القومي المصرية',
                description: vehicle.nationalIdFront != null
                    ? 'تم رفع المستند ومراجعته'
                    : 'بانتظار استكمال صورة البطاقة',
                expiryDate: isVerified ? 'موثّق ✓' : 'قيد المراجعة',
                status: docStatus,
              ),
              VerificationDocItem(
                id: 'doc_license',
                title: 'رخصة القيادة الشخصية',
                description: vehicle.driverLicenseFront != null
                    ? 'تم رفع رخصة القيادة بنجاح'
                    : 'بانتظار رفع رخصة القيادة',
                expiryDate: isVerified ? 'سارية ومعتمدة' : 'قيد المراجعة',
                status: docStatus,
              ),
              VerificationDocItem(
                id: 'doc_vehicle_reg',
                title: 'رخصة تسيير المركبة (الملكية)',
                description: vehicle.licensePlate.isNotEmpty
                    ? '${vehicle.vehicleModel} (${vehicle.licensePlate})'
                    : 'بيانات المركبة قيد الاستكمال',
                expiryDate: isVerified ? 'معتمدة ✓' : 'قيد المراجعة',
                status: docStatus,
              ),
            ];

      emit(state.copyWith(
        isFullyVerified: isVerified,
        captainName: name,
        nationalIdMasked: phone,
        documents: docs,
        isLoading: false,
      ));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(isLoading: false));
    }
  }

  void reuploadDocument(String docId) {
    emit(state.copyWith(
      message: 'تم فتح نافذة تحميل المستند الجديد للمراجعة',
    ));
  }
}
