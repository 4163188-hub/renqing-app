import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/widgets/gift_card.dart';

void main() {
  testWidgets('GiftCard shows sent gift in red', (tester) async {
    final gift = Gift(
      name: '张三', amount: 500.0,
      direction: GiftDirection.sent,
      occasion: '婚礼', date: DateTime(2026, 5, 10),
    );

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: GiftCard(gift: gift))),
    );

    expect(find.text('张三'), findsOneWidget);
    expect(find.text('¥500.00'), findsOneWidget);
    expect(find.text('婚礼'), findsOneWidget);
    expect(find.text('随礼'), findsOneWidget);
  });
}
