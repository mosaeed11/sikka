import 'package:equatable/equatable.dart';

enum DocumentStatus {
  approved,
  pending,
  rejected,
  expired,
}

class VerificationDocItem extends Equatable {
  final String id;
  final String title;
  final String description;
  final String expiryDate;
  final DocumentStatus status;

  const VerificationDocItem({
    required this.id,
    required this.title,
    required this.description,
    required this.expiryDate,
    this.status = DocumentStatus.approved,
  });

  VerificationDocItem copyWith({
    String? id,
    String? title,
    String? description,
    String? expiryDate,
    DocumentStatus? status,
  }) {
    return VerificationDocItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, title, description, expiryDate, status];
}

class VerificationState extends Equatable {
  final bool isFullyVerified;
  final String captainName;
  final String nationalIdMasked;
  final List<VerificationDocItem> documents;
  final bool isLoading;
  final String? message;

  const VerificationState({
    this.isFullyVerified = true,
    this.captainName = 'أحمد محمد',
    this.nationalIdMasked = '٢٩٥٠٨١٢******',
    this.documents = const [],
    this.isLoading = false,
    this.message,
  });

  VerificationState copyWith({
    bool? isFullyVerified,
    String? captainName,
    String? nationalIdMasked,
    List<VerificationDocItem>? documents,
    bool? isLoading,
    String? message,
  }) {
    return VerificationState(
      isFullyVerified: isFullyVerified ?? this.isFullyVerified,
      captainName: captainName ?? this.captainName,
      nationalIdMasked: nationalIdMasked ?? this.nationalIdMasked,
      documents: documents ?? this.documents,
      isLoading: isLoading ?? this.isLoading,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
        isFullyVerified,
        captainName,
        nationalIdMasked,
        documents,
        isLoading,
        message,
      ];
}
