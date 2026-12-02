import 'package:intl/intl.dart';

final df = DateFormat('dd.MM.yyyy');
String day(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
String fmt(dynamic d) =>
    d == null ? '—' : df.format(DateTime.parse(d.toString()).toLocal());
int numOf(dynamic n) => (n as num?)?.toInt() ?? 0;
typedef RowData = Map<String, dynamic>;
DateTime monthLater(DateTime d) {
  final end = DateTime(d.year, d.month + 2, 0).day;
  return DateTime(d.year, d.month + 1, d.day > end ? end : d.day);
}

RowData mapOf(dynamic v) => Map<String, dynamic>.from(v as Map);
List<RowData> listOf(dynamic v) => (v as List).map(mapOf).toList();
