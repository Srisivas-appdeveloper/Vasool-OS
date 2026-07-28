import 'package:equatable/equatable.dart';

enum AuditEventType {
  loginSuccess,
  loginFailed,
  logout,
  passwordChange,
  customerCreated,
  customerUpdated,
  collectionEntry,
  collectionUpdated,
  settingsChanged,
  adminAction,
}

class AuditEvent extends Equatable {
  const AuditEvent({
    required this.id,
    required this.eventType,
    required this.actorId,
    required this.timestamp,
    this.details = const <String, Object?>{},
    this.status = 'SUCCESS',
    this.businessId,
    this.deviceId,
  });

  factory AuditEvent.fromJson(Map<String, Object?> json) => AuditEvent(
        id: json['id'] as String? ?? '',
        eventType: AuditEventType.values.firstWhere(
          (e) => e.name == (json['eventType'] as String?),
          orElse: () => AuditEventType.adminAction,
        ),
        actorId: json['actorId'] as String? ?? '',
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now().toUtc(),
        details: (json['details'] as Map<Object?, Object?>?)?.map(
              (k, v) => MapEntry(k.toString(), v),
            ) ??
            const <String, Object?>{},
        status: json['status'] as String? ?? 'SUCCESS',
        businessId: json['businessId'] as String?,
        deviceId: json['deviceId'] as String?,
      );

  final String id;
  final AuditEventType eventType;
  final String actorId;
  final DateTime timestamp;
  final Map<String, Object?> details;
  final String status;
  final String? businessId;
  final String? deviceId;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'eventType': eventType.name,
        'actorId': actorId,
        'timestamp': timestamp.toIso8601String(),
        'details': details,
        'status': status,
        'businessId': businessId,
        'deviceId': deviceId,
      };

  @override
  List<Object?> get props => <Object?>[
        id,
        eventType,
        actorId,
        timestamp,
        details,
        status,
        businessId,
        deviceId,
      ];
}
