import 'package:intl/intl.dart';

String formatSubscriptionDate(String dateStr) {
  try {
    final date = DateTime.parse(dateStr);
    return DateFormat('MMM dd, yyyy').format(date);
  } catch (e) {
    return dateStr;
  }
}
