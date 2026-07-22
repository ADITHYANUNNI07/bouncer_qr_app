import 'package:intl/intl.dart';

class TimezoneUtils {
  /// Convert UTC DateTime to IST (Indian Standard Time)
  /// IST is UTC + 5:30
  static DateTime toIST(DateTime utcTime) =>
      utcTime.add(const Duration(hours: 5, minutes: 30));

  /// Convert IST DateTime to UTC
  static DateTime toUTC(DateTime istTime) =>
      istTime.subtract(const Duration(hours: 5, minutes: 30));

  /// Format UTC DateTime to IST string with custom format
  static String formatUTCtoIST(DateTime utcTime, String format) {
    final istTime = toIST(utcTime);
    return DateFormat(format).format(istTime);
  }

  /// Format UTC DateTime to IST with default format (MMM d, y • h:mm a)
  static String formatUTCtoISTDefault(DateTime utcTime) =>
      formatUTCtoIST(utcTime, 'MMM d, y • h:mm a');

  /// Format UTC DateTime to IST with date and time format (EEEE, MMMM d, y • h:mm a)
  static String formatUTCtoISTFull(DateTime utcTime) =>
      formatUTCtoIST(utcTime, 'EEEE, MMMM d, y • h:mm a');

  /// Parse UTC string and convert to IST DateTime
  static DateTime parseUTCtoIST(String utcString) {
    final utcTime = DateTime.parse(utcString);
    return toIST(utcTime);
  }

  /// Get current IST time
  static DateTime nowIST() => toIST(DateTime.now().toUtc());

  /// Check if a UTC time is today in IST
  static bool isToday(DateTime utcTime) {
    final istTime = toIST(utcTime);
    final nowIst = nowIST();
    return istTime.year == nowIst.year &&
        istTime.month == nowIst.month &&
        istTime.day == nowIst.day;
  }

  /// Get relative time string (e.g., "2 hours ago", "Just now")
  static String getRelativeTime(DateTime utcTime) {
    final istTime = toIST(utcTime);
    final nowIst = nowIST();
    final difference = nowIst.difference(istTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min${difference.inMinutes > 1 ? 's' : ''} ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else {
      return formatUTCtoIST(utcTime, 'MMM d, y');
    }
  }
}
