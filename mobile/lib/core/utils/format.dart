import 'package:intl/intl.dart';

String mad(num v) => '${NumberFormat('#,##0', 'en').format(v.round())} MAD';
String pct(num v) => '${v >= 0 ? '+' : ''}${v.toStringAsFixed(1)}%';
String dateTime(DateTime d) => DateFormat('dd/MM/yyyy HH:mm', 'en').format(d);
double? parseNum(String? s) => double.tryParse((s ?? '').trim().replaceAll(',', '.'));

/// 4.0 -> "4", 0.5 -> "0.5"
String n0(dynamic v) {
  final d = (v as num).toDouble();
  return d == d.roundToDouble() ? d.toInt().toString() : d.toString();
}
