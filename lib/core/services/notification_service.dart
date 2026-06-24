import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flax/models/notification_model.dart';
import 'package:flax/utils/logger.dart';

/// A service dedicated to managing the full lifecycle of notifications in Firestore.
class NotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  /// Fetches a paginated list of notifications for a given user.
  Future<List<AppNotificationModel>> fetchNotifications({
    required String uid,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _db
          .collection('notifications')
          .where('recipientUid', isEqualTo: uid)
          .orderBy('createdOn', descending: true);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.limit(limit).get();
      
      return snapshot.docs
          .map((doc) => AppNotificationModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
          
    } catch (e) {
      logger.e("Error fetching notifications: $e");
      return [];
    }
  }

  /// Creates and sends a notification to a list of recipients.
  Future<void> sendNotification({
    required List<String> recipientUids,
    required String title,
    required String body,
    required NotificationType type,
    required String primaryEntityId,
    String? actorUid,
    String actorName = 'Flax',
    String? actorProfilePicUrl,
    Map<String, dynamic> metadata = const {},
  }) async {
    if (recipientUids.isEmpty) return;

    final Set<String> uniqueRecipients = recipientUids.toSet();
    if(actorUid != null) {
      uniqueRecipients.remove(actorUid);
    }
    
    if (uniqueRecipients.isEmpty) return;

    final int expiresOn = DateTime.now().add(const Duration(days: 60)).millisecondsSinceEpoch;

    final recipientList = uniqueRecipients.toList();
    for (int i = 0; i < recipientList.length; i += 500) {
      final batch = _db.batch();
      final end = (i + 500 < recipientList.length) ? i + 500 : recipientList.length;
      final sublist = recipientList.sublist(i, end);

      for (final recipientUid in sublist) {
        final docRef = _db.collection('notifications').doc();
        final notification = AppNotificationModel(
          id: docRef.id,
          recipientUid: recipientUid,
          actorUid: actorUid,
          actorName: actorName,
          actorProfilePicUrl: actorProfilePicUrl,
          type: type,
          title: title,
          body: body,
          primaryEntityId: primaryEntityId,
          createdOn: 0, // Will be set by server timestamp
          expiresOn: expiresOn,
          metadata: metadata,
        );
        batch.set(docRef, notification.toMap());
      }
      
      try {
        await batch.commit();
        logger.i("Notification batch sent to ${sublist.length} recipients.");
      } catch (e) {
        logger.e("Error committing notification batch: $e");
      }
    }
  }

  /// Marks a single notification as read.
  Future<void> markAsRead(String notificationId) async {
    try {
      await _db.collection('notifications').doc(notificationId).update({'isRead': true});
    } catch (e) {
      logger.w("Failed to mark notification as read: $e");
    }
  }

  /// Marks all unread notifications for a user as read.
  Future<void> markAllAsRead(String uid) async {
    try {
      final querySnapshot = await _db
          .collection('notifications')
          .where('recipientUid', isEqualTo: uid)
          .where('isRead', isEqualTo: false)
          .limit(500)
          .get();
          
      if(querySnapshot.docs.isEmpty) return;

      final batch = _db.batch();
      for (final doc in querySnapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      logger.e("Mark all as read error: $e");
    }
  }

  /// Deletes notifications that have passed their `expiresOn` timestamp.
  Future<void> cleanUpExpiredNotifications() async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final snapshot = await _db
          .collection('notifications')
          .where('expiresOn', isLessThan: now)
          .limit(500)
          .get();

      if (snapshot.docs.isEmpty) {
        logger.i("No expired notifications to clean up.");
        return;
      }

      final batch = _db.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      logger.i("Cleaned up ${snapshot.docs.length} expired notifications.");
    } catch (e) {
      logger.e("Error cleaning up expired notifications: $e");
    }
  }
}
