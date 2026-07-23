import 'package:intl/intl.dart';

extension FormatNumberOnNum on num {
  String toDecimalPattern() {
    // final formatter = NumberFormat.decimalPattern('de_DE');
    final formatter = NumberFormat('#,###');

    return formatter.format(this);
  }
}
