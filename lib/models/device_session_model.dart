class DeviceSession {
  final String deviceId;
  final String deviceName;
  final String deviceType;
  final String ipAddress;
  final String? fcmToken;
  final int lastLogin;

  DeviceSession({
    required this.deviceId,
    required this.deviceName,
    required this.deviceType,
    required this.ipAddress,
    this.fcmToken,
    required this.lastLogin,
  });

  Map<String, dynamic> toMap() => {
    'deviceId': deviceId,
    'deviceName': deviceName,
    'deviceType': deviceType,
    'ipAddress': ipAddress,
    'fcmToken': fcmToken,
    'lastLogin': lastLogin,
  };

  factory DeviceSession.fromMap(Map<String, dynamic> map) => DeviceSession(
    deviceId: map['deviceId'] ?? '',
    deviceName: map['deviceName'] ?? 'Unknown Device',
    deviceType: map['deviceType'] ?? 'Web',
    ipAddress: map['ipAddress'] ?? '',
    fcmToken: map['fcmToken'] ?? '',
    lastLogin: map['lastLogin'] ?? 0,
  );
}