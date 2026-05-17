import 'dart:convert';
import 'package:renqing_app/models/gift.dart';

class ExportService {
  static String toCsv(List<Gift> gifts) {
    final buffer = StringBuffer();
    buffer.writeln('姓名,金额,方向,事由,日期,备注');

    for (final gift in gifts) {
      final dir = gift.direction == GiftDirection.sent ? '随礼' : '敬收';
      final date = gift.date.toIso8601String().substring(0, 10);
      final fields = [
        gift.name,
        gift.amount.toString(),
        dir,
        gift.occasion,
        date,
        gift.note ?? '',
      ];
      buffer.writeln(fields.map(_escapeCsvField).join(','));
    }

    return buffer.toString();
  }

  static String _escapeCsvField(String field) {
    if (field.contains(',') || field.contains('"') || field.contains('\n')) {
      return '"${field.replaceAll('"', '""')}"';
    }
    return field;
  }

  static String toJson(List<Gift> gifts) {
    final list = gifts.map((g) => {
      'name': g.name,
      'amount': g.amount,
      'direction': g.direction == GiftDirection.sent ? '随礼' : '敬收',
      'occasion': g.occasion,
      'date': g.date.toIso8601String().substring(0, 10),
      'note': g.note,
    }).toList();

    return const JsonEncoder.withIndent('  ').convert(list);
  }
}
