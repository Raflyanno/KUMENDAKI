import '../models/entities.dart';
import '../models/enums.dart';

class ApiResponse<T> {
  final int statusCode;
  final String message;
  final T? data;

  const ApiResponse({
    required this.statusCode,
    required this.message,
    this.data,
  });

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// N1: Simulasi Middleware Otorisasi RBAC sisi Server (PATCH /admin/mountains/:id/status)
class RbacService {
  static ApiResponse<SafetyAuditLog> authorizeStatusUpdate({
    required AppUser actor,
    required Mountain mountain,
    required VolcanicStatus newStatus,
    required String referenceSource,
  }) {
    if (actor.role != UserRole.admin) {
      return const ApiResponse(
        statusCode: 403,
        message:
            'HTTP 403 Forbidden: Hanya peran Pengelola/Admin yang berhak mengubah status gunung.',
      );
    }

    if (referenceSource.trim().isEmpty) {
      return const ApiResponse(
        statusCode: 400,
        message:
            'HTTP 400 Bad Request: Sumber rujukan resmi (mis. MAGMA Indonesia/PVMBG) wajib dicantumkan.',
      );
    }

    final auditLog = SafetyAuditLog(
      id: 'audit_${DateTime.now().millisecondsSinceEpoch}',
      mountainId: mountain.id,
      mountainName: mountain.name,
      adminId: actor.id,
      adminName: actor.displayName,
      previousStatus: mountain.volcanicStatus,
      newStatus: newStatus,
      referenceSource: referenceSource.trim(),
      changedAt: DateTime.now(),
    );

    return ApiResponse(
      statusCode: 200,
      message: 'Status gunung berhasil diperbarui dan dicatat pada SAFETY_AUDIT_LOGS.',
      data: auditLog,
    );
  }

  static bool canStartHike(AppUser actor) => actor.role != UserRole.guest;
}
