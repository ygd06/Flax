import 'device_session_model.dart';

class Seller {
  final String uid;
  final String businessId;

  // --- Personal Info ---
  final String name;
  final String email;
  final String phone;
  final String profilePicUrl;
  final String verification;

  // --- Roles & Permissions ---
  final String role;
  final List<String> permissions;

  // --- Account Status ---
  final String status;
  final List<DeviceSession> loggedInDevices;


  // --- Timestamps ---
  final int createdOn;
  final int lastLogin;

  Seller({
    required this.uid,
    required this.businessId,
    required this.name,
    this.email = '',
    this.verification = "unverified",
    required this.phone,
    this.profilePicUrl = '',
    this.role = 'Owner',
    this.permissions = const [],
    this.status = 'Active',
    this.loggedInDevices = const [],
    this.createdOn = 0,
    this.lastLogin = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'businessId': businessId,
      'name': name,
      'email': email,
      'phone': phone,
      'profilePicUrl': profilePicUrl,
      'role': role,
      'permissions': permissions,
      'verification': verification,
      'status': status,
      'loggedInDevices': loggedInDevices.map((x) => x.toMap()).toList(),
      'createdOn': createdOn,
      'lastLogin': lastLogin,
    };
  }

  factory Seller.fromMap(Map<String, dynamic> map) {
    return Seller(
      uid: map['uid'] ?? '',
      businessId: map['businessId'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      profilePicUrl: map['profilePicUrl'] ?? '',
      role: map['role'] ?? 'SellerStaff',
      permissions: List<String>.from(map['permissions'] ?? []),
      status: map['status'] ?? 'Active',
      verification: map['verification'] ?? 'unverified',
      loggedInDevices: map['loggedInDevices'] != null
          ? List<DeviceSession>.from(
              map['loggedInDevices']?.map((x) => DeviceSession.fromMap(x)))
          : [],
      createdOn: map['createdOn'] ?? 0,
      lastLogin: map['lastLogin'] ?? 0,
    );
  }

  Seller copyWith({
    String? uid,
    String? businessId,
    String? name,
    String? email,
    String? phone,
    String? profilePicUrl,
    String? verification,
    String? role,
    List<String>? permissions,
    String? status,
    List<DeviceSession>? loggedInDevices,
        List<String>? notificationIds,
    int? createdOn,
    int? lastLogin,
  }) {
    return Seller(
      uid: uid ?? this.uid,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      role: role ?? this.role,
      verification: verification ?? this.verification,
      permissions: permissions ?? this.permissions,
      status: status ?? this.status,
      loggedInDevices: loggedInDevices ?? this.loggedInDevices,
      createdOn: createdOn ?? this.createdOn,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }
}