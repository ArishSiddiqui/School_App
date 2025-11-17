extension StringExtension on String {
  bool isValidMobileNum() {
    return RegExp(r'^[0-9]{10}$').hasMatch(this);
  }

  bool isValidEmail() {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(this);
  }

  bool get isValidNumber => RegExp(r'^\d+(\.\d+)?$').hasMatch(this);
  bool get isStrongPassword => RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#\$&*~]).{8,}$',
  ).hasMatch(this);

  String formatToIndianDate() {
    // 1. If null or empty → return empty string
    if (trim().isEmpty) {
      return "";
    }

    try {
      // 2. Try converting to DateTime
      final date = DateTime.tryParse(this);

      // 3. If not a valid date → return empty string
      if (date == null) return "";

      // 4. Format manually (DD-MM-YYYY)
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();

      return "$day-$month-$year";
    } catch (e) {
      // 5. On any error, return empty
      return "";
    }
  }
}
