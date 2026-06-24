import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flax/models/admin_model.dart';
import 'package:flax/models/customer_model.dart';
import 'package:flax/models/device_session_model.dart';
import 'package:flax/models/seller_model.dart';
import 'package:flax/utils/logger.dart';

import 'notification_service.dart';

enum UserRole { admin, customer, seller }

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  CollectionReference get adminsRef => _db.collection('admins');
  CollectionReference get customersRef => _db.collection('customers');
  CollectionReference get sellersRef => _db.collection('sellers');

  Future<Admin?> getAdmin(String uid) async {
    try {
      DocumentSnapshot doc = await adminsRef.doc(uid).get();
      return doc.exists ? Admin.fromMap(doc.data() as Map<String, dynamic>) : null;
    } catch (e) {
      logger.e("Firestore Error (getAdmin): $e");
      return null;
    }
  }

  Future<Customer?> getCustomer(String uid) async {
    try {
      DocumentSnapshot doc = await customersRef.doc(uid).get();
      return doc.exists ? Customer.fromMap(doc.data() as Map<String, dynamic>) : null;
    } catch (e) {
      logger.e("Firestore Error (getCustomer): $e");
      return null;
    }
  }

  Future<Seller?> getSeller(String uid) async {
    try {
      DocumentSnapshot doc = await sellersRef.doc(uid).get();
      return doc.exists ? Seller.fromMap(doc.data() as Map<String, dynamic>) : null;
    } catch (e) {
      logger.e("Firestore Error (getSeller): $e");
      return null;
    }
  }
  
  Future<Seller?> getSellerByPhone(String phone) async {
    try {
      QuerySnapshot snapshot = await sellersRef.where('phone', isEqualTo: phone).limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        return Seller.fromMap(snapshot.docs.first.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      logger.e("Firestore Error (getSellerByPhone): $e");
      return null;
    }
  }

  Future<Seller?> getSellerByEmail(String email) async {
    try {
      QuerySnapshot snapshot = await sellersRef.where('email', isEqualTo: email).limit(1).get();
      if (snapshot.docs.isNotEmpty) {
        return Seller.fromMap(snapshot.docs.first.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      logger.e("Firestore Error (getSellerByEmail): $e");
      return null;
    }
  }

  Future<void> createUser(dynamic user, UserRole role) async {
    try {
      final ref = _getCollectionForRole(role);
      await ref.doc(user.uid).set(user.toMap());
      logger.i("${role.name.capitalize()} created: ${user.uid}");
    } catch (e) {
      logger.e("Firestore Error (createUser): $e");
      throw Exception("Failed to create user.");
    }
  }

  Future<void> updateSellerData(Seller seller) async {
    try {
      await sellersRef.doc(seller.uid).update(seller.toMap());
      logger.i("Seller profile updated: ${seller.uid}");
    } catch (e) {
      logger.e("Firestore Error (updateSellerData): $e");
      throw Exception("Failed to update seller profile.");
    }
  }

  Future<void> updateSellerBusinessId(String uid, String businessId) async {
    try {
      await sellersRef.doc(uid).update({'businessId': businessId});
      logger.i("Seller businessId updated for user: $uid");
    } catch (e) {
      logger.e("Firestore Error (updateSellerBusinessId): $e");
      throw Exception("Failed to update seller business ID.");
    }
  }

  Future<void> updateEmail(String uid, String newEmail) async {
    try {
      await sellersRef.doc(uid).update({'email': newEmail});
      logger.i("Seller email updated: $uid");
    } catch (e) {
      logger.e("Firestore Error (updateEmail): $e");
      throw Exception("Failed to update seller email.");
    }
  }

  Future<void> updateDeviceSession(String uid, DeviceSession newSession, UserRole role, {String? fcmToken}) async {
    final docRef = _getCollectionForRole(role).doc(uid);
    try {
      await _db.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(docRef);
        if (!snapshot.exists) return;

        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

        List<DeviceSession> devices = (data['loggedInDevices'] as List<dynamic>?)
            ?.map((d) => DeviceSession.fromMap(d))
            .toList() ?? [];

        devices.removeWhere((d) => d.deviceId == newSession.deviceId);
        devices.add(newSession);

        List<String> tokens = List<String>.from(data['notificationIds'] ?? []);
        if (fcmToken != null && !tokens.contains(fcmToken)) {
          tokens.add(fcmToken);
        }

        transaction.update(docRef, {
          'loggedInDevices': devices.map((d) => d.toMap()).toList(),
          'notificationIds': tokens,
          'lastLogin': DateTime.now().millisecondsSinceEpoch,
        });
      });
    } catch (e) {
      logger.e("Firestore Error (updateDeviceSession for ${role.name}): $e");
    }
  }

  Future<bool> verifyAndUpdateSession({
    required String uid,
    required String deviceId,
    required String? fcmToken,
    required UserRole role,
  }) async {
    final docRef = _getCollectionForRole(role).doc(uid);

    try {
      return await _db.runTransaction<bool>((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(docRef);
        if (!snapshot.exists) return false;

        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

        List<DeviceSession> devices = (data['loggedInDevices'] as List<dynamic>?)
            ?.map((d) => DeviceSession.fromMap(d))
            .toList() ?? [];

        final int deviceIndex = devices.indexWhere((d) => d.deviceId == deviceId);

        if (deviceIndex == -1) {
          return false;
        }

        final existingDevice = devices[deviceIndex];
        Map<String, dynamic> deviceMap = existingDevice.toMap();
        deviceMap['lastLogin'] = DateTime.now().millisecondsSinceEpoch;
        devices[deviceIndex] = DeviceSession.fromMap(deviceMap);

        List<String> tokens = List<String>.from(data['notificationIds'] ?? []);
        bool tokensChanged = false;

        if (fcmToken != null && !tokens.contains(fcmToken)) {
          tokens.add(fcmToken);
          tokensChanged = true;
        }

        transaction.update(docRef, {
          'loggedInDevices': devices.map((d) => d.toMap()).toList(),
          'lastLogin': DateTime.now().millisecondsSinceEpoch,
          if (tokensChanged) 'notificationIds': tokens,
        });

        return true;
      });
    } catch (e) {
      logger.e("Session verification failed: $e");
      return false;
    }
  }

  Future<void> removeDeviceSession(String uid, String deviceId, UserRole role) async {
    final docRef = _getCollectionForRole(role).doc(uid);
    try {
      DocumentSnapshot snapshot = await docRef.get();
      if (!snapshot.exists) return;

      Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
      List<DeviceSession> devices = (data['loggedInDevices'] as List<dynamic>?)
          ?.map((d) => DeviceSession.fromMap(d))
          .toList() ?? [];

      devices.removeWhere((d) => d.deviceId == deviceId);


      await docRef.update({
        'loggedInDevices': devices.map((d) => d.toMap()).toList(),
      });
    } catch (e) {
      logger.e("Firestore Error (removeDeviceSession for ${role.name}): $e");
    }
  }

  Future<void> removeAllOtherDeviceSessions(String uid, String currentDeviceId, String? currentFcmToken) async {
    final docRef = sellersRef.doc(uid);
    try {
      DocumentSnapshot snapshot = await docRef.get();
      if (!snapshot.exists) return;

      Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
      List<DeviceSession> devices = (data['loggedInDevices'] as List<dynamic>?)
          ?.map((d) => DeviceSession.fromMap(d))
          .toList() ?? [];

      DeviceSession? currentDevice = devices.firstWhere((d) => d.deviceId == currentDeviceId);
      
      final List<String> newNotificationIds = [];
      if (currentFcmToken != null) {
        newNotificationIds.add(currentFcmToken);
      }
      
      await docRef.update({
        'loggedInDevices': [currentDevice.toMap()],
        'notificationIds': newNotificationIds,
      });
    } catch (e) {
      logger.e("Firestore Error (removeAllOtherDeviceSessions): $e");
      throw Exception("Failed to remove other device sessions.");
    }
  }

  CollectionReference _getCollectionForRole(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return adminsRef;
      case UserRole.customer:
        return customersRef;
      case UserRole.seller:
        return sellersRef;
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}