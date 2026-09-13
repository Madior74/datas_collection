import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/activity/data/models/activity_type.dart';

class ActivityModel {
  final String id;
  final String userId;
  final String userEmail;
  final String? userName;
  final ActivityType type;
  final String entity; 
  final String? entityId;
  final String? entityLabel; 
  final Map<String, dynamic>? metadata; // données additionnelles
  final DateTime timestamp;
  final String? ipAddress;
  final String? deviceId;

  ActivityModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    this.userName,
    required this.type,
    required this.entity,
    this.entityId,
    this.entityLabel,
    this.metadata,
    required this.timestamp,
    this.ipAddress,
    this.deviceId,
  });

  factory ActivityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ActivityModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userEmail: data['userEmail'] ?? '',
      userName: data['userName'],
      type: ActivityType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => ActivityType.create,
      ),
      entity: data['entity'] ?? '',
      entityId: data['entityId'],
      entityLabel: data['entityLabel'],
      metadata: data['metadata'] as Map<String, dynamic>?,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      ipAddress: data['ipAddress'],
      deviceId: data['deviceId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'userName': userName,
      'type': type.name,
      'entity': entity,
      'entityId': entityId,
      'entityLabel': entityLabel,
      'metadata': metadata,
      'timestamp': Timestamp.fromDate(timestamp),
      'ipAddress': ipAddress,
      'deviceId': deviceId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  ActivityModel copyWith({
    String? id,
    String? userId,
    String? userEmail,
    String? userName,
    ActivityType? type,
    String? entity,
    String? entityId,
    String? entityLabel,
    Map<String, dynamic>? metadata,
    DateTime? timestamp,
    String? ipAddress,
    String? deviceId,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      userName: userName ?? this.userName,
      type: type ?? this.type,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      entityLabel: entityLabel ?? this.entityLabel,
      metadata: metadata ?? this.metadata,
      timestamp: timestamp ?? this.timestamp,
      ipAddress: ipAddress ?? this.ipAddress,
      deviceId: deviceId ?? this.deviceId,
    );
  }
}
