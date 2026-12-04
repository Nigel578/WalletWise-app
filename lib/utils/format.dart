import 'package:intl/intl.dart';

String money(double v) => NumberFormat.currency(symbol: '\$').format(v);
String dayLabel(DateTime d) => DateFormat('EEE, d MMM yyyy').format(d);
String shortDate(DateTime d) => DateFormat('d MMM').format(d);
