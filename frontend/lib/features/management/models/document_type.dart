class DocumentType {
  const DocumentType({
    required this.id,
    required this.entityTypeId,
    required this.code,
    required this.label,
    this.description,
    this.defaultValidityDays,
    required this.defaultReminderDays,
    required this.isRequired,
    required this.isActive,
    required this.sortOrder,
  });

  final String id;
  final String entityTypeId;
  final String code;
  final String label;
  final String? description;
  final int? defaultValidityDays;
  final int defaultReminderDays;
  final bool isRequired;
  final bool isActive;
  final int sortOrder;

  factory DocumentType.fromJson(Map<String, dynamic> json) {
    return DocumentType(
      id: json['id']?.toString() ?? '',
      entityTypeId: json['entity_type_id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      description: json['description']?.toString(),
      defaultValidityDays: _toInt(json['default_validity_days']),
      defaultReminderDays: _toInt(json['default_reminder_days']) ?? 0,
      isRequired: _toBool(json['is_required']),
      isActive: _toBool(json['is_active']),
      sortOrder: _toInt(json['sort_order']) ?? 0,
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;

    final text = value?.toString().toLowerCase();

    return text == 'true' || text == '1';
  }
}
