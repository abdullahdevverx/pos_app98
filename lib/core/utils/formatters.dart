import 'package:intl/intl.dart';

class Fmt {
  static String money(num n) => NumberFormat.currency(locale: 'en_PK', symbol: 'Rs ').format(n);
}