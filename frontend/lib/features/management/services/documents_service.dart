import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/company_document.dart';
import '../models/document_type.dart';

class DocumentsService {
  DocumentsService._();

  static Future<List<DocumentType>> getDocumentTypes() async {
    try {
      final response = await ApiClient.instance.get(
        '/auth/company/document-types',
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      final types = data['document_types'] as List<dynamic>? ?? [];

      return types
          .map(
            (item) =>
                DocumentType.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on DioException catch (error) {
      throw Exception(
        _messageFromError(
          error,
          'Impossible de charger les types de documents.',
        ),
      );
    }
  }

  static Future<List<CompanyDocument>> getDocuments() async {
    try {
      final response = await ApiClient.instance.get('/auth/company/documents');

      final data = Map<String, dynamic>.from(response.data as Map);

      final documents = data['documents'] as List<dynamic>? ?? [];

      return documents
          .map(
            (item) => CompanyDocument.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } on DioException catch (error) {
      throw Exception(
        _messageFromError(error, 'Impossible de charger les documents.'),
      );
    }
  }

  static Future<CompanyDocument> getDocument(String documentId) async {
    try {
      final response = await ApiClient.instance.get(
        '/auth/company/documents/$documentId',
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      return CompanyDocument.fromJson(
        Map<String, dynamic>.from(data['document'] as Map),
      );
    } on DioException catch (error) {
      throw Exception(
        _messageFromError(error, 'Impossible de charger le document.'),
      );
    }
  }

  static Future<String> createDocument({
    required String entityTypeId,
    required String entityId,
    required String documentTypeId,
    String? reference,
    DateTime? issuedAt,
    required DateTime expiresAt,
    int? reminderDays,
    String? notes,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        '/auth/company/documents',
        data: {
          'entity_type_id': entityTypeId,
          'entity_id': entityId,
          'document_type_id': documentTypeId,
          'reference': _nullableString(reference),
          'issued_at': _dateOnly(issuedAt),
          'expires_at': _dateOnly(expiresAt),
          'reminder_days': reminderDays,
          'notes': _nullableString(notes),
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final id = data['id'];

      if (id is! String || id.isEmpty) {
        throw Exception(
          'Le serveur a créé le document mais n’a pas retourné son identifiant.',
        );
      }

      return id;
    } on DioException catch (error) {
      throw Exception(
        _messageFromError(error, 'Impossible de créer le document.'),
      );
    }
  }

  static Future<CompanyDocument> updateDocument({
    required String documentId,
    String? documentTypeId,
    String? reference,
    DateTime? issuedAt,
    DateTime? expiresAt,
    int? reminderDays,
    bool? isValid,
    String? notes,
  }) async {
    try {
      final data = <String, dynamic>{};

      if (documentTypeId != null) {
        data['document_type_id'] = documentTypeId;
      }

      if (reference != null) {
        data['reference'] = _nullableString(reference);
      }

      if (issuedAt != null) {
        data['issued_at'] = _dateOnly(issuedAt);
      }

      if (expiresAt != null) {
        data['expires_at'] = _dateOnly(expiresAt);
      }

      if (reminderDays != null) {
        data['reminder_days'] = reminderDays;
      }

      if (isValid != null) {
        data['is_valid'] = isValid;
      }

      if (notes != null) {
        data['notes'] = _nullableString(notes);
      }

      final response = await ApiClient.instance.patch(
        '/auth/company/documents/$documentId',
        data: data,
      );

      final responseData = Map<String, dynamic>.from(response.data as Map);

      return CompanyDocument.fromJson(
        Map<String, dynamic>.from(responseData['document'] as Map),
      );
    } on DioException catch (error) {
      throw Exception(
        _messageFromError(error, 'Impossible de modifier le document.'),
      );
    }
  }

  static Future<CompanyDocument> uploadFile({
    required String documentId,
    required String filePath,
    required String fileName,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });

      final response = await ApiClient.instance.post(
        '/auth/company/documents/$documentId/file',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      return CompanyDocument.fromJson(
        Map<String, dynamic>.from(data['document'] as Map),
      );
    } on DioException catch (error) {
      throw Exception(
        _messageFromError(error, 'Impossible d’envoyer le fichier.'),
      );
    }
  }

  static Future<Uint8List> downloadFile(String documentId) async {
    try {
      final response = await ApiClient.instance.get<List<int>>(
        '/auth/company/documents/$documentId/file',
        options: Options(responseType: ResponseType.bytes),
      );

      return Uint8List.fromList(response.data ?? []);
    } on DioException catch (error) {
      throw Exception(
        _messageFromError(error, 'Impossible de télécharger le fichier.'),
      );
    }
  }

  static Future<void> removeFile(String documentId) async {
    try {
      await ApiClient.instance.delete(
        '/auth/company/documents/$documentId/file',
      );
    } on DioException catch (error) {
      throw Exception(
        _messageFromError(error, 'Impossible de supprimer le fichier.'),
      );
    }
  }

  static Future<void> deleteDocument(String documentId) async {
    try {
      await ApiClient.instance.delete('/auth/company/documents/$documentId');
    } on DioException catch (error) {
      throw Exception(
        _messageFromError(error, 'Impossible de supprimer le document.'),
      );
    }
  }

  static String? _nullableString(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    return value.trim();
  }

  static String? _dateOnly(DateTime? value) {
    if (value == null) return null;

    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';
  }

  static String _messageFromError(DioException error, String fallback) {
    final data = error.response?.data;

    if (data is Map) {
      final message = data['message'];

      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }

    return fallback;
  }
}
