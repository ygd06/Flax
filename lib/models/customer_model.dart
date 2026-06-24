import 'device_session_model.dart';

class Customer {
  final String uid;
  final String accountType;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final String profilePicUrl;

  // --- Business-Specific Profile (Optional) ---
  final String? businessName;
  final String? taxId; // GSTIN in India, optional for individuals
  final String verificationStatus; // 'Pending', 'Verified', 'Rejected'
  final List<BusinessDocument> businessDocuments;

  // --- E-commerce Fields (Universal) ---
  final List<Address> shippingAddresses;
  final String? defaultShippingAddressId;
  final Address? billingAddress;

  // --- Preferences (Universal) ---
  final CommunicationPreferences preferences;

  // --- Account Status & Security (Universal) ---
  final String status;
  final List<DeviceSession> loggedInDevices;

  // --- Timestamps ---
  final int createdOn;
  final int lastLogin;

  Customer({
    required this.uid,
    this.accountType = 'Individual',
    this.contactName = '',
    this.contactEmail = '',
    this.contactPhone = '',
    this.profilePicUrl = '',
    this.businessName,
    this.taxId,
    this.verificationStatus = 'Pending',
    this.businessDocuments = const [],
    this.shippingAddresses = const [],
    this.defaultShippingAddressId,
    this.billingAddress,
    this.preferences = const CommunicationPreferences(),
    this.status = 'Active',
    this.loggedInDevices = const [],
    this.createdOn = 0,
    this.lastLogin = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'accountType': accountType,
      'contactName': contactName,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'profilePicUrl': profilePicUrl,
      'businessName': businessName,
      'taxId': taxId,
      'verificationStatus': verificationStatus,
      'businessDocuments': businessDocuments.map((x) => x.toMap()).toList(),
      'shippingAddresses': shippingAddresses.map((x) => x.toMap()).toList(),
      'defaultShippingAddressId': defaultShippingAddressId,
      'billingAddress': billingAddress?.toMap(),
      'preferences': preferences.toMap(),
      'status': status,
      'loggedInDevices': loggedInDevices.map((x) => x.toMap()).toList(),
      'createdOn': createdOn,
      'lastLogin': lastLogin,
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      uid: map['uid'] ?? '',
      accountType: map['accountType'] ?? 'Individual',
      contactName: map['contactName'] ?? '',
      contactEmail: map['contactEmail'] ?? '',
      contactPhone: map['contactPhone'] ?? '',
      profilePicUrl: map['profilePicUrl'] ?? '',
      businessName: map['businessName'],
      taxId: map['taxId'],
      verificationStatus: map['verificationStatus'] ?? 'Pending',
      businessDocuments: List<BusinessDocument>.from(map['businessDocuments']?.map((x) => BusinessDocument.fromMap(x)) ?? []),
      shippingAddresses: List<Address>.from(map['shippingAddresses']?.map((x) => Address.fromMap(x)) ?? []),
      defaultShippingAddressId: map['defaultShippingAddressId'],
      billingAddress: map['billingAddress'] != null ? Address.fromMap(map['billingAddress']) : null,
      preferences: map['preferences'] != null ? CommunicationPreferences.fromMap(map['preferences']) : const CommunicationPreferences(),
      status: map['status'] ?? 'Active',
      loggedInDevices: List<DeviceSession>.from(map['loggedInDevices']?.map((x) => DeviceSession.fromMap(x)) ?? []),
      createdOn: map['createdOn'] ?? 0,
      lastLogin: map['lastLogin'] ?? 0,
    );
  }
}

class Address {
  final String id;
  final String attention;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final String phone;

  Address({
    required this.id,
    this.attention = '',
    this.addressLine1 = '',
    this.addressLine2 = '',
    this.city = '',
    this.state = '',
    this.postalCode = '',
    this.country = 'India',
    this.phone = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'attention': attention,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'country': country,
      'phone': phone,
    };
  }

  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      id: map['id'] ?? '',
      attention: map['attention'] ?? '',
      addressLine1: map['addressLine1'] ?? '',
      addressLine2: map['addressLine2'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      postalCode: map['postalCode'] ?? '',
      country: map['country'] ?? '',
      phone: map['phone'] ?? '',
    );
  }
}

class BusinessDocument {
  final String title;
  final String documentUrl;
  final int uploadedOn;

  BusinessDocument({
    required this.title,
    required this.documentUrl,
    required this.uploadedOn,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'documentUrl': documentUrl,
      'uploadedOn': uploadedOn,
    };
  }

  factory BusinessDocument.fromMap(Map<String, dynamic> map) {
    return BusinessDocument(
      title: map['title'] ?? '',
      documentUrl: map['documentUrl'] ?? '',
      uploadedOn: map['uploadedOn'] ?? 0,
    );
  }
}

class CommunicationPreferences {
  final bool emailForOrders;
  final bool smsForOrders;
  final bool emailForPromotions;

  const CommunicationPreferences({
    this.emailForOrders = true,
    this.smsForOrders = true,
    this.emailForPromotions = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'emailForOrders': emailForOrders,
      'smsForOrders': smsForOrders,
      'emailForPromotions': emailForPromotions,
    };
  }

  factory CommunicationPreferences.fromMap(Map<String, dynamic> map) {
    return CommunicationPreferences(
      emailForOrders: map['emailForOrders'] ?? true,
      smsForOrders: map['smsForOrders'] ?? true,
      emailForPromotions: map['emailForPromotions'] ?? true,
    );
  }
}
