class Validators {
  static String? requiredField(String? v, {String label = 'Field'}) {
    if (v == null || v.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r"^[\w-.]+@([\w-]+\.)+[\w-]{2,4}\$").hasMatch(v.trim());
    if (!ok) return 'Invalid email';
    return null;
  }

  static String? minLen(String? v, int len, {String label = 'Password'}) {
    if (v == null || v.length < len) return '$label must be at least $len chars';
    return null;
  }
}