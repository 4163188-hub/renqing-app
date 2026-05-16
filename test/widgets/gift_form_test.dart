import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renqing_app/widgets/gift_form.dart';

void main() {
  testWidgets('GiftForm validates required fields', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: GiftForm())),
    );

    final saveButton = find.text('保存');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('请输入姓名'), findsOneWidget);
    expect(find.text('请输入金额'), findsOneWidget);
  });

  testWidgets('GiftForm fills in existing gift data for edit', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: GiftForm(
        initialName: '张三',
        initialAmount: '500',
      ))),
    );

    expect(find.text('张三'), findsOneWidget);
    final nameField = tester.widget<TextFormField>(find.byType(TextFormField).first);
    expect(nameField.initialValue, '张三');
  });
}
