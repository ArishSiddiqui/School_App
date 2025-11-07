import '../const/app_const.dart';

const List<String> months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

extension DateExtension on DateTime {
  /// Get Date as [day-month-year]
  String get toDateText => "$day-$month-$year";

  /// Get Date as [yyyy-MM-dd HH:mm:ss]
  String get toYMDHMS => "$year-$month-$day $hour:$minute:$second";

  String toNamedSuffixFormat() {
    String day = this.day.toString();
    String suffix = _getDaySuffix(this.day);
    String month = months[this.month - 1];
    String year = this.year.toString();

    return "$day$suffix $month $year";
  }

  /// Get Date as [UserID_Day-Month-Year_hour_min_sec_microsec]
  String toUniqueID() {
    return "${userID}_$day-$month-${year}_${hour}_${minute}_${second}_$microsecond";
  }

  String _getDaySuffix(int day) {
    if (day >= 11 && day <= 13) {
      return 'th';
    }
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }
}
