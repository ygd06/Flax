import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'logger.dart';

var boxShadow = <BoxShadow>[
  BoxShadow(
    color: Colors.black.withOpacity(0.03),
    blurRadius: 15,
    offset: const Offset(0, 5),
  ),
];

Future<bool> openWebPage(String url) async {
  final Uri uri = Uri.parse(url);

  try {
    await launchUrl(uri);
    return true;
  } catch (e) {
    logger.i('Error launching URL: $e');
    return false;
  }
}

Future<void> openPhoneDialPad(String phoneNumber) async {
  final Uri uri = Uri(scheme: 'tel', path: phoneNumber);
  try {
    await launchUrl(uri);
  } catch (e) {
    logger.i('Error launching dial pad: $e');
  }
}

Future<void> openEmail(String email) async {
  final Uri uri = Uri(
    scheme: 'mailto',
    path: email,
  );
  try {
    await launchUrl(uri);
  } catch (e) {
    logger.i('Error launching email: $e');
  }
}

Future<void> openAddressInMaps(String address) async {
  final Uri uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}');
  try {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch Maps for: $address';
    }
  } catch (e) {
    logger.i('Error launching maps: $e');
  }
}

Future<String> getDeviceId() async {
  final deviceInfo = DeviceInfoPlugin();
  String id;

  if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo;
    id = androidInfo.id;
  } else if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    id = iosInfo.identifierForVendor ?? "None";
  } else {
    id = "None";
  }

  return id;
}

Future<String> getDeviceName() async {
  final deviceInfo = DeviceInfoPlugin();

  if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo;
    return androidInfo.model ?? "Unknown Android Device";
  } else if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    return iosInfo.name ?? "Unknown iOS Device";
  } else {
    return "Unknown Device";
  }
}

Future<String> getIpAddress() async {
  final info = NetworkInfo();
  final wifiIP = await info.getWifiIP();
  return wifiIP ?? "Unknown IP";
}

Future<String> getDeviceType() async {
  if (kIsWeb) {
    return "Web";
  }

  final deviceInfo = DeviceInfoPlugin();

  if (Platform.isAndroid) {
    return "Android";
  }
  else if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    if (iosInfo.model.toLowerCase().contains("ipad")) {
      return "iPad";
    }
    return "iPhone";
  }
  else if (Platform.isMacOS) {
    return "Mac";
  }
  else if (Platform.isWindows) {
    return "Windows";
  }
  else if (Platform.isLinux) {
    return "Linux";
  }
  return "Unknown";
}

int parseTimestamp(dynamic value) {
  if (value == null) return 0;
  if (value is Timestamp) return value.millisecondsSinceEpoch;
  if (value is int) return value;
  return 0;
}

String formatEpochToDate(int epochSeconds) {
  final dobDateTime = DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000);

  final day = dobDateTime.day;
  final month = getFullMonth(dobDateTime.month);
  final year = dobDateTime.year;

  return '${getDateSuffix(day)} $month, $year';
}

String formatEpochToShortDate(int epochSeconds) {
  final dobDateTime = DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000);

  final day = dobDateTime.day;
  final month = getShortMonth(dobDateTime.month);
  final year = dobDateTime.year % 1000;

  return '${getDateSuffix(day)} $month, $year';
}

String getFullMonth(int month) {
  switch (month) {
    case 1:
      return 'January';
    case 2:
      return 'February';
    case 3:
      return 'March';
    case 4:
      return 'April';
    case 5:
      return 'May';
    case 6:
      return 'June';
    case 7:
      return 'July';
    case 8:
      return 'August';
    case 9:
      return 'September';
    case 10:
      return 'October';
    case 11:
      return 'November';
    case 12:
      return 'December';
    default:
      return '';
  }
}

String getShortMonth(int month) {
  switch (month) {
    case 1:
      return 'Jan';
    case 2:
      return 'Feb';
    case 3:
      return 'Mar';
    case 4:
      return 'Apr';
    case 5:
      return 'May';
    case 6:
      return 'Jun';
    case 7:
      return 'Jul';
    case 8:
      return 'Aug';
    case 9:
      return 'Sep';
    case 10:
      return 'Oct';
    case 11:
      return 'Nov';
    case 12:
      return 'Dec';
    default:
      return '';
  }
}

String getDateSuffix(int day) {
  String daySuffix;
  if (day % 10 == 1 && day != 11) {
    daySuffix = 'st';
  } else if (day % 10 == 2 && day != 12) {
    daySuffix = 'nd';
  } else if (day % 10 == 3 && day != 13) {
    daySuffix = 'rd';
  } else {
    daySuffix = 'th';
  }

  return '$day$daySuffix';
}

String capitalizeFirstLetter(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

({Color text,String parsedText, Color bg, IconData icon}) getTaskStatusAttributes(String status) {
  switch (status.toLowerCase().trim()) {
    case 'urgent':
    case 'todo':
      return (text: Colors.red.shade700,parsedText: "To Do", bg: Colors.red.shade50,icon: Icons.circle_outlined);

    case 'high':
    case 'meeting':
      return (text: Colors.orange.shade700,parsedText: "Meeting", bg: Colors.orange.shade50,icon: Icons.co_present_outlined);

    case 'ongoing':
    case 'in progress':
    case 'in_progress':
      return (text: Colors.blue.shade700,parsedText: "In Progress", bg: Colors.blue.shade50,icon: Icons.incomplete_circle);

    case 'low':
    case 'completed':
    case 'done':
      return (text: Colors.green.shade700,parsedText: "Done", bg: Colors.green.shade50,icon: Icons.check_circle);

    case 'pending':
    case 'review':
      return (text: Colors.purple.shade700,parsedText: "Review", bg: Colors.purple.shade50,icon: Icons.rate_review_outlined);

    default:
      return (text: Colors.grey.shade700,parsedText: status, bg: Colors.grey.shade50, icon: Icons.pending);
  }
}

({Color text, Color bg,String parsedText, IconData icon}) getPriorityAttributes(String priority) {
  switch (priority.toLowerCase().trim()) {
    case 'urgent':
    case 'critical':
      return (
      text: Colors.red.shade700,
      bg: Colors.red.shade50,
      icon: Icons.priority_high_rounded,
      parsedText: "Urgent"
      );

    case 'high':
    case 'important':
      return (
      text: Colors.orange.shade700,
      bg: Colors.orange.shade50,
      icon: Icons.keyboard_double_arrow_up_rounded,
      parsedText: "High"
      );

    case 'medium':
    case 'normal':
      return (
      text: Colors.blue.shade700,
      bg: Colors.blue.shade50,
      icon: Icons.horizontal_rule_rounded,
      parsedText: "Medium"
      );

    case 'low':
      return (
      text: Colors.green.shade700,
      bg: Colors.green.shade50,
      icon: Icons.keyboard_double_arrow_down_rounded,
      parsedText: "Low"
      );

    default:
      return (
      text: Colors.blue.shade700,
      bg: Colors.blue.shade50,
      icon: Icons.horizontal_rule_rounded,
      parsedText: "Medium"
      );
  }
}

({Color text, String parsedText, Color bg, IconData icon}) getActivityStatusAttributes(String label) {
  switch (label.toLowerCase().trim()) {

    case 'completed':
      return (
      text: Colors.green.shade800,
      parsedText: "Completed",
      bg: Colors.green.shade100,
      icon: Icons.check_circle_outline
      );

    case 'planned':
      return (
      text: Colors.blue.shade800,
      parsedText: "Planned",
      bg: Colors.blue.shade100,
      icon: Icons.event_note
      );

    case 'cancelled':
      return (
      text: Colors.red.shade800,
      parsedText: "Cancelled",
      bg: Colors.red.shade100,
      icon: Icons.cancel_outlined
      );

    case 'visited':
      return (
      text: Colors.purple.shade800,
      parsedText: "Visited",
      bg: Colors.purple.shade100,
      icon: Icons.people
      );

    case 'postponed':
      return (
      text: Colors.orange.shade800,
      parsedText: "Postponed",
      bg: Colors.orange.shade100,
      icon: Icons.schedule
      );

    default:
      return (
      text: Colors.grey.shade800,
      parsedText: label,
      bg: Colors.grey.shade200,
      icon: Icons.info_outline
      );
  }
}

({Color text, String parsedText, Color bg, IconData icon}) getActivityOutcomeAttributes(String label) {
  switch (label.toLowerCase().trim()) {
    case 'interested':
      return (
      text: Colors.purple.shade800,
      parsedText: "Interested",
      bg: Colors.purple.shade100,
      icon: Icons.thumb_up_alt_outlined
      );

    case 'not interested':
    case 'not_interested':
      return (
      text: Colors.deepOrange.shade800,
      parsedText: "Not Interested",
      bg: Colors.deepOrange.shade100,
      icon: Icons.thumb_down_alt_outlined
      );

    case 'follow-up':
    case 'follow_up':
      return (
      text: Colors.cyan.shade800,
      parsedText: "Follow Up",
      bg: Colors.cyan.shade100,
      icon: Icons.next_plan_outlined
      );

    case 'pending':
      return (
      text: Colors.blueGrey.shade800,
      parsedText: "Pending",
      bg: Colors.blueGrey.shade100,
      icon: Icons.hourglass_empty_outlined
      );

    default:
      return (
      text: Colors.grey.shade800,
      parsedText: label,
      bg: Colors.grey.shade200,
      icon: Icons.help_outline
      );
  }
}

String getProfilePicUrl(String uid) {
  const String bucketName = 'in-look.firebasestorage.app';

  final String path = 'employees/$uid/profile.jpg';

  final String encodedPath = Uri.encodeComponent(path);

  return 'https://firebasestorage.googleapis.com/v0/b/$bucketName/o/$encodedPath?alt=media';
}

class CustomCacheManager {
  static CacheManager instance = CacheManager(
    Config(
      'profileCache',
      stalePeriod: const Duration(days: 7),
      maxNrOfCacheObjects: 50,
    ),
  );
}

Widget getFileIcon(String type) {
  IconData icon;
  Color color;

  if (['pdf'].contains(type)) {
    icon = Icons.picture_as_pdf;
    color = Colors.red;
  } else if (['doc', 'docx'].contains(type)) {
    icon = Icons.description;
    color = Colors.blue;
  } else if (['xls', 'xlsx', 'csv'].contains(type)) {
    icon = Icons.table_chart;
    color = Colors.green;
  } else if (['zip', 'rar'].contains(type)) {
    icon = Icons.folder_zip;
    color = Colors.orange;
  } else if (['mp4', 'video'].contains(type)) {
    icon = Icons.video_file_rounded;
    color = Colors.deepOrangeAccent;
  } else if (['ppt', 'pptx'].contains(type)) {
    icon = Icons.slideshow;
    color = Colors.deepOrange;
  } else {
    icon = Icons.insert_drive_file;
    color = Colors.grey;
  }

  return Center(child: Icon(icon, color: color, size: 24));
}

List<String> generateSearchKeywords({
  required String instituteName,
    String? city,
    String? phone,
    String? email,
}) {
  List<String> keywords = [];

  void addTokens(String? text) {
    if (text == null || text.isEmpty) return;

    String lowerText = text.toLowerCase().trim();

    keywords.add(lowerText);

    List<String> words = lowerText.split(' ');
    keywords.addAll(words);
  }

  addTokens(instituteName);
  addTokens(city);
  addTokens(phone);
  addTokens(email);

  return keywords.toSet().toList();
}

final states = [
  "Karnataka",
  "Andhra Pradesh",
  "Telangana",
  "Tamil Nadu",
  "Kerala",

  "Andaman and Nicobar Islands",
  "Arunachal Pradesh",
  "Assam",
  "Bihar",
  "Chandigarh",
  "Chhattisgarh",
  "Dadra and Nagar Haveli and Daman and Diu",
  "Delhi",
  "Goa",
  "Gujarat",
  "Haryana",
  "Himachal Pradesh",
  "Jammu and Kashmir",
  "Jharkhand",
  "Ladakh",
  "Lakshadweep",
  "Madhya Pradesh",
  "Maharashtra",
  "Manipur",
  "Meghalaya",
  "Mizoram",
  "Nagaland",
  "Odisha",
  "Puducherry",
  "Punjab",
  "Rajasthan",
  "Sikkim",
  "Tripura",
  "Uttar Pradesh",
  "Uttarakhand",
  "West Bengal"
];


({Color color, String parsedText}) getColorFromName(String colorName) {
  final rawInput = colorName.trim();
  final key = rawInput.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  String formatName(String text) {
    if (text.isEmpty) return "";
    return text.split(RegExp(r'[\s-_]'))
        .map((word) => word.isNotEmpty ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}' : '')
        .join(' ');
  }

  if (_colorMap.containsKey(key)) {
    return (color: _colorMap[key]!, parsedText: formatName(rawInput));
  }

  try {
    if (rawInput.startsWith('#') || rawInput.length == 6 || rawInput.length == 8) {
      final buffer = StringBuffer();
      if (rawInput.length == 6 || rawInput.length == 7) buffer.write('ff');
      buffer.write(rawInput.replaceFirst('#', ''));
      return (color: Color(int.parse(buffer.toString(), radix: 16)), parsedText: rawInput.toUpperCase());
    }
  } catch (_) {}

  return (color: Colors.grey.shade200, parsedText: formatName(rawInput));
}

const Map<String, Color> _colorMap = {
  // --- Grayscale ---
  'black': Colors.black,
  'white': Colors.white,
  'grey': Colors.grey,
  'gray': Colors.grey,
  'darkgrey': Color(0xFFA9A9A9),
  'lightgrey': Color(0xFFD3D3D3),
  'charcoal': Color(0xFF36454F),
  'slate': Color(0xFF708090),
  'silver': Color(0xFFC0C0C0),
  'offwhite': Color(0xFFFAF9F6),

  // --- Reds & Pinks ---
  'red': Colors.red,
  'crimson': Color(0xFFDC143C),
  'brickred': Color(0xFFCB4154),
  'firebrick': Color(0xFFB22222),
  'maroon': Color(0xFF800000),
  'burgundy': Color(0xFF800020),
  'pink': Colors.pink,
  'hotpink': Color(0xFFFF69B4),
  'salmon': Color(0xFFFA8072),
  'coral': Color(0xFFFF7F50),
  'rose': Color(0xFFFF007F),
  'fuchsia': Color(0xFFFF00FF),
  'magenta': Color(0xFFFF00FF),

  // --- Oranges & Yellows ---
  'orange': Colors.orange,
  'darkorange': Color(0xFFFF8C00),
  'amber': Colors.amber,
  'yellow': Colors.yellow,
  'gold': Color(0xFFFFD700),
  'mustard': Color(0xFFFFDB58),
  'khaki': Color(0xFFF0E68C),

  // --- Greens ---
  'green': Colors.green,
  'lime': Colors.lime,
  'limegreen': Color(0xFF32CD32),
  'forestgreen': Color(0xFF228B22),
  'olive': Color(0xFF808000),
  'olivegreen': Color(0xFF556B2F),
  'sage': Color(0xFF8A9A5B),
  'sagegreen': Color(0xFF8A9A5B),
  'emerald': Color(0xFF50C878),
  'mint': Color(0xFF3EB489),
  'teal': Colors.teal,
  'turquoise': Color(0xFF40E0D0),

  // --- Blues ---
  'blue': Colors.blue,
  'navy': Color(0xFF000080),
  'navyblue': Color(0xFF000080),
  'royal': Color(0xFF4169E1),
  'royalblue': Color(0xFF4169E1),
  'skyblue': Color(0xFF87CEEB),
  'cyan': Colors.cyan,
  'aqua': Color(0xFF00FFFF),
  'indigo': Colors.indigo,
  'denim': Color(0xFF1560BD),
  'midnight': Color(0xFF191970),
  'midnightblue': Color(0xFF191970),

  // --- Purples ---
  'purple': Colors.purple,
  'violet': Color(0xFFEE82EE),
  'lavender': Color(0xFFE6E6FA),
  'plum': Color(0xFFDDA0DD),
  'lilac': Color(0xFFC8A2C8),
  'mauve': Color(0xFFE0B0FF),

  // --- Browns & Neutrals ---
  'brown': Colors.brown,
  'chocolate': Color(0xFFD2691E),
  'coffee': Color(0xFF6F4E37),
  'tan': Color(0xFFD2B48C),
  'beige': Color(0xFFF5F5DC),
  'sand': Color(0xFFC2B280),
  'cream': Color(0xFFFFFDD0),
  'ivory': Color(0xFFFFFFF0),
  'taupe': Color(0xFF483C32),
  'camel': Color(0xFFC19A6B),
};


int sortSizes(String a, String b) {
  const letterOrder = {
    "XXS": 1, "XS": 2, "S": 3, "M": 4, "L": 5,
    "XL": 6, "XXL": 7, "2XL": 8, "3XL": 9, "4XL": 10, "5XL": 11
  };

  final valA = a.toUpperCase();
  final valB = b.toUpperCase();

  final rankA = letterOrder[valA];
  final rankB = letterOrder[valB];

  if (rankA != null && rankB != null) {
    return rankA.compareTo(rankB);
  }

  if (rankA != null && rankB == null) return -1;
  if (rankA == null && rankB != null) return 1;

  final numA = double.tryParse(valA);
  final numB = double.tryParse(valB);

  if (numA != null && numB != null) {
    return numA.compareTo(numB);
  }

  return valA.compareTo(valB);
}
