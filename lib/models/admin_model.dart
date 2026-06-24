import 'device_session_model.dart';

/// Represents a Super Admin or a member of the platform's management team.
/// This model is for internal users who have privileged access to the app's data.
class Admin {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String profilePicUrl;
  final String role; // 'Super Admin', 'Support', 'Finance'
  final List<String> permissions;
  final String status; // 'Active', 'Suspended'
  final int lastLogin;
  final int createdOn;
  final List<DeviceSession> loggedInDevices;

  Admin({
    required this.uid,
    required this.name,
    required this.email,
    this.phone = '',
    this.profilePicUrl = '',
    this.role = 'Super Admin',
    this.permissions = const [],
    this.status = 'Active',
    this.lastLogin = 0,
    this.createdOn = 0,
    this.loggedInDevices = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'profilePicUrl': profilePicUrl,
      'role': role,
      'permissions': permissions,
      'status': status,
      'lastLogin': lastLogin,
      'createdOn': createdOn,
      'loggedInDevices': loggedInDevices.map((x) => x.toMap()).toList(),
    };
  }

  factory Admin.fromMap(Map<String, dynamic> map) {
    return Admin(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      profilePicUrl: map['profilePicUrl'] ?? '',
      role: map['role'] ?? 'Super Admin',
      permissions: List<String>.from(map['permissions'] ?? []),
      status: map['status'] ?? 'Active',
      lastLogin: map['lastLogin'] ?? 0,
      createdOn: map['createdOn'] ?? 0,
      loggedInDevices: map['loggedInDevices'] != null
          ? List<DeviceSession>.from(
              map['loggedInDevices']?.map((x) => DeviceSession.fromMap(x)))
          : [],
    );
  }

  Admin copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? profilePicUrl,
    String? role,
    List<String>? permissions,
    String? status,
    int? lastLogin,
    int? createdOn,
    List<DeviceSession>? loggedInDevices,
  }) {
    return Admin(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      status: status ?? this.status,
      lastLogin: lastLogin ?? this.lastLogin,
      createdOn: createdOn ?? this.createdOn,
      loggedInDevices: loggedInDevices ?? this.loggedInDevices,
    );
  }
}
