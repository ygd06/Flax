import 'package:intl/intl.dart';

// ==========================================
// 1. RELATIVE TIME ("Just now", "2 hours ago")
// ==========================================
String formatTimeAgo(int epoch) {
  final date = _getDateTime(epoch);
  final now = DateTime.now();
  final difference = now.difference(date);

  if (difference.inSeconds < 60) {
    return 'just now';
  } else if (difference.inMinutes < 60) {
    return '${difference.inMinutes}m ago';
  } else if (difference.inHours < 24) {
    return '${difference.inHours}h ago';
  } else if (difference.inDays < 7) {
    return '${difference.inDays}d ago';
  } else if (difference.inDays < 30) {
    final weeks = (difference.inDays / 7).floor();
    return '$weeks week${weeks == 1 ? '' : 's'} ago';
  } else if (difference.inDays < 365) {
    final months = (difference.inDays / 30).floor();
    return '$months month${months == 1 ? '' : 's'} ago';
  } else {
    final years = (difference.inDays / 365).floor();
    return '$years year${years == 1 ? '' : 's'} ago';
  }
}

// ==========================================
// 2. READABLE DATE ("12th Jan 2025")
// ==========================================
String formatDate(int epoch) {
  final date = _getDateTime(epoch);
  final day = date.day;
  final suffix = _getOrdinalSuffix(day);
  final month = DateFormat('MMM').format(date); // Jan, Feb
  final year = date.year;

  return '$day$suffix $month $year';
}

// ==========================================
// 3. FULL DATE TIME ("12th Jan, 10:30 AM")
// ==========================================
String formatDateTime(int epoch) {
  final date = _getDateTime(epoch);
  final time = DateFormat('h:mm a').format(date); // 10:30 AM
  return '${formatDate(epoch)}, $time';
}

// ==========================================
// 4. CHAT STYLE ("10:30 AM", "Yesterday", "12/05/24")
// ==========================================
String formatChatTime(int epoch) {
  final date = _getDateTime(epoch);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dateToCheck = DateTime(date.year, date.month, date.day);

  final diff = today.difference(dateToCheck).inDays;

  if (diff == 0) {
    return DateFormat('h:mm a').format(date);
  } else if (diff == 1) {
    return "Yesterday";
  } else if (diff < 7) {
    return DateFormat('EEEE').format(date);
  } else {
    return DateFormat('dd/MM/yy').format(date);
  }
}

// ==========================================
// 5. DAYS REMAINING ("Today", "5 days left", "Overdue")
// ==========================================
String getDaysStatus(int epoch) {
  final date = _getDateTime(epoch);
  final now = DateTime.now();

  final dateDay = DateTime(date.year, date.month, date.day);
  final today = DateTime(now.year, now.month, now.day);

  final difference = dateDay.difference(today).inDays;

  if (difference == 0) {
    return "Today";
  } else if (difference == 1) {
    return "Tomorrow";
  } else if (difference > 0) {
    return "$difference days left";
  } else {
    final daysAgo = difference.abs();
    return daysAgo == 1 ? "Yesterday" : "Overdue by $daysAgo days";
  }
}

// ==========================================
// INTERNAL HELPERS (Do not modify)
// ==========================================

/// Handles Seconds (10 digits) vs Milliseconds (13 digits) automatically
DateTime _getDateTime(int epoch) {
  if (epoch < 100000000000) {
    return DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
  } else {
    return DateTime.fromMillisecondsSinceEpoch(epoch);
  }
}

/// Returns st, nd, rd, th
String _getOrdinalSuffix(int day) {
  if (day >= 11 && day <= 13) return 'th';
  switch (day % 10) {
    case 1: return 'st';
    case 2: return 'nd';
    case 3: return 'rd';
    default: return 'th';
  }
}