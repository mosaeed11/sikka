import 'package:flutter_bloc/flutter_bloc.dart';
import 'verification_state.dart';

class VerificationCubit extends Cubit<VerificationState> {
  VerificationCubit()
      : super(
          const VerificationState(
            documents: [
              VerificationDocItem(
                id: 'doc_nid',
                title: 'بطاقة الرقم القومي المصرية',
                description: 'تمت المطابقة والتحقق مع السجل المدني',
                expiryDate: 'سارية حتى أغسطس ٢٠٢٩',
                status: DocumentStatus.approved,
              ),
              VerificationDocItem(
                id: 'doc_license',
                title: 'رخصة القيادة الشخصية (خاصة)',
                description: 'رخصة سارية وصالحة لقيادة المركبات الملاكي',
                expiryDate: 'سارية حتى يناير ٢٠٢٨',
                status: DocumentStatus.approved,
              ),
              VerificationDocItem(
                id: 'doc_vehicle_reg',
                title: 'رخصة تسيير المركبة (الملكية)',
                description: 'لوحات معدنية (س ق ل ٧٤٢) محافظة القاهرة',
                expiryDate: 'سارية حتى مايو ٢٠٢٧',
                status: DocumentStatus.approved,
              ),
              VerificationDocItem(
                id: 'doc_inspection',
                title: 'فحص الحالة الفنية وأمان سِكّة',
                description: 'فحص معتمد لسلامة الإطارات والمكابح والتكييف',
                expiryDate: 'سارٍ حتى مارس ٢٠٢٧',
                status: DocumentStatus.approved,
              ),
            ],
          ),
        );

  void reuploadDocument(String docId) {
    emit(state.copyWith(
      message: 'تم فتح نافذة تحميل المستند الجديد للمراجعة',
    ));
  }
}
