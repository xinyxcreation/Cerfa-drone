class CompanyDocument {
  const CompanyDocument({
    required this.id,
    required this.entityTypeId,
    required this.entityId,
    required this.documentTypeId,
    required this.reference,
    required this.issuedAt,
    required this.expiresAt,
    required this.reminderDays,
    required this.fileOriginalName,
    required this.fileStoredName,
    required this.fileStoragePath,
    required this.fileMimeType,
    required this.fileSize,
    required this.isValid,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
    required this.syncCursor,
    required this.documentCode,
    required this.documentLabel,
    required this.documentDescription,
    required this.defaultValidityDays,
    required this.defaultReminderDays,
    required this.isRequired,
  });

  final String id;
  final String entityTypeId;
  final String entityId;
  final String documentTypeId;

  final String? reference;
  final DateTime? issuedAt;
  final DateTime? expiresAt;
  final int? reminderDays;

  final String? fileOriginalName;
  final String? fileStoredName;
  final String? fileStoragePath;
  final String? fileMimeType;
  final int? fileSize;

  final bool isValid;
  final String? notes;

  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  final int syncCursor;

  final String documentCode;
  final String documentLabel;
  final String? documentDescription;
  final int? defaultValidityDays;
  final int defaultReminderDays;
  final bool isRequired;

  bool get hasFile =>
      fileStoragePath != null &&
      fileStoragePath!.isNotEmpty &&
      fileOriginalName != null &&
      fileOriginalName!.isNotEmpty;

  bool get isExpired {
    if (expiresAt == null) {
      return false;
    }

    final today = DateTime.now();

    final dateOnly = DateTime(today.year, today.month, today.day);

    return expiresAt!.isBefore(dateOnly);
  }

  bool get isExpiringSoon {
    if (expiresAt == null || isExpired) {
      return false;
    }

    final today = DateTime.now();
    final reminder = reminderDays ?? 30;

    final limit = today.add(Duration(days: reminder));

    return !expiresAt!.isAfter(limit);
  }

  factory CompanyDocument.fromJson(Map<String, dynamic> json) {
    return CompanyDocument(
      id: json['id']?.toString() ?? '',
      entityTypeId: json['entity_type_id']?.toString() ?? '',
      entityId: json['entity_id']?.toString() ?? '',
      documentTypeId: json['document_type_id']?.toString() ?? '',
      reference: json['reference']?.toString(),
      issuedAt: _toDate(json['issued_at']),
      expiresAt: _toDate(json['expires_at']),
      reminderDays: _toInt(json['reminder_days']),
      fileOriginalName: json['file_original_name']?.toString(),
      fileStoredName: json['file_stored_name']?.toString(),
      fileStoragePath: json['file_storage_path']?.toString(),
      fileMimeType: json['file_mime_type']?.toString(),
      fileSize: _toInt(json['file_size']),
      isValid: _toBool(json['is_valid']),
      notes: json['notes']?.toString(),
      createdAt: _toDate(json['created_at']),
      updatedAt: _toDate(json['updated_at']),
      deletedAt: _toDate(json['deleted_at']),
      syncCursor: _toInt(json['sync_cursor']) ?? 0,
      documentCode: json['document_code']?.toString() ?? '',
      documentLabel: json['document_label']?.toString() ?? '',
      documentDescription: json['document_description']?.toString(),
      defaultValidityDays: _toInt(json['default_validity_days']),
      defaultReminderDays: _toInt(json['default_reminder_days']) ?? 0,
      isRequired: _toBool(json['is_required']),
    );
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;

    final text = value?.toString().toLowerCase();

    return text == 'true' || text == '1';
  }
}
