import 'package:equatable/equatable.dart';

enum NotificationCategory {
  business,
  system,
  security,
}

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timestamp,
    this.isRead = false,
    this.deepLinkRoute,
    this.payload = const <String, Object?>{},
  });

  factory AppNotification.fromJson(Map<String, Object?> json) => AppNotification(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        category: NotificationCategory.values.firstWhere(
          (e) => e.name == (json['category'] as String?),
          orElse: () => NotificationCategory.business,
        ),
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now().toUtc(),
        isRead: (json['isRead'] as bool?) ?? false,
        deepLinkRoute: json['deepLinkRoute'] as String?,
        payload: (json['payload'] as Map<Object?, Object?>?)?.map(
              (k, v) => MapEntry(k.toString(), v),
            ) ??
            const <String, Object?>{},
      );

  final String id;
  final String title;
  final String body;
  final NotificationCategory category;
  final DateTime timestamp;
  final bool isRead;
  final String? deepLinkRoute;
  final Map<String, Object?> payload;

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    NotificationCategory? category,
    DateTime? timestamp,
    bool? isRead,
    String? deepLinkRoute,
    Map<String, Object?>? payload,
  }) =>
      AppNotification(
        id: id ?? this.id,
        title: title ?? this.title,
        body: body ?? this.body,
        category: category ?? this.category,
        timestamp: timestamp ?? this.timestamp,
        isRead: isRead ?? this.isRead,
        deepLinkRoute: deepLinkRoute ?? this.deepLinkRoute,
        payload: payload ?? this.payload,
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'title': title,
        'body': body,
        'category': category.name,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
        'deepLinkRoute': deepLinkRoute,
        'payload': payload,
      };

  @override
  List<Object?> get props => <Object?>[
        id,
        title,
        body,
        category,
        timestamp,
        isRead,
        deepLinkRoute,
        payload,
      ];
}
