import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  // RFQ & Negotiation
  newRfqRequest,
  rfqMessageReceived,
  rfqQuoteUpdated,

  // Orders
  orderPlaced,
  orderStatusUpdate,
  sampleOrderPlaced,

  // Shipments
  shipmentDispatched,

  // Account Management
  accountVerificationApproved,
  accountVerificationRejected,

  // General
  platformAnnouncement,
  general
}

class AppNotificationModel {
  final String id;
  final String recipientUid;
  final String? actorUid;
  final String actorName;
  final String? actorProfilePicUrl;

  // --- Core Content ---
  final NotificationType type;
  final String title;
  final String body;

  // --- Context & Navigation ---
  final String primaryEntityId; 
  
  // --- Status & Timestamps ---
  final bool isRead;
  final int createdOn;
  final int expiresOn;

  // --- Additional Data ---
  final Map<String, dynamic> metadata;

  AppNotificationModel({
    required this.id,
    required this.recipientUid,
    this.actorUid,
    required this.actorName,
    this.actorProfilePicUrl,
    required this.type,
    required this.title,
    required this.body,
    required this.primaryEntityId,
    this.isRead = false,
    required this.createdOn,
    required this.expiresOn,
    this.metadata = const {},
  });

  Map<String, dynamic> toMap() {
    return {
      'recipientUid': recipientUid,
      'actorUid': actorUid,
      'actorName': actorName,
      'actorProfilePicUrl': actorProfilePicUrl,
      'type': type.name,
      'title': title,
      'body': body,
      'primaryEntityId': primaryEntityId,
      'isRead': isRead,
      'createdOn': FieldValue.serverTimestamp(),
      'expiresOn': expiresOn,
      'metadata': metadata,
    };
  }

  factory AppNotificationModel.fromMap(Map<String, dynamic> map, String docId) {


    return AppNotificationModel(
      id: docId,
      recipientUid: map['recipientUid'] ?? '',
      actorUid: map['actorUid'],
      actorName: map['actorName'] ?? 'Flax',
      actorProfilePicUrl: map['actorProfilePicUrl'],
      type: NotificationType.values.byName(map['type'] ?? 'general'),
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      primaryEntityId: map['primaryEntityId'] ?? '',
      isRead: map['isRead'] ?? false,
      createdOn: map['createdOn'],
      expiresOn: map['expiresOn'],
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
    );
  }
}
