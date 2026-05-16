import 'package:flutter_test/flutter_test.dart';
import 'package:renqing_app/models/gift.dart';

void main() {
  group('Gift', () {
    test('should create a Gift with required fields', () {
      final gift = Gift(
        name: '张三',
        amount: 500.0,
        direction: GiftDirection.sent,
        occasion: '婚礼',
        date: DateTime(2026, 5, 10),
      );

      expect(gift.name, '张三');
      expect(gift.amount, 500.0);
      expect(gift.direction, GiftDirection.sent);
      expect(gift.occasion, '婚礼');
      expect(gift.date, DateTime(2026, 5, 10));
      expect(gift.note, isNull);
    });

    test('copyWith should return new instance with updated fields', () {
      final gift = Gift(
        id: 1,
        name: '张三',
        amount: 500.0,
        direction: GiftDirection.sent,
        occasion: '婚礼',
        date: DateTime(2026, 5, 10),
      );

      final updated = gift.copyWith(amount: 600.0, note: '加了红包');

      expect(updated.id, 1);
      expect(updated.amount, 600.0);
      expect(updated.note, '加了红包');
      expect(updated.name, '张三');
    });

    test('copyWith should allow clearing note', () {
      final gift = Gift(
        id: 1,
        name: '张三',
        amount: 500.0,
        direction: GiftDirection.sent,
        occasion: '婚礼',
        date: DateTime(2026, 5, 10),
        note: '红包',
      );

      final cleared = gift.copyWith(note: null);
      expect(cleared.note, isNull);
    });

    test('toMap and fromMap should be reversible', () {
      final gift = Gift(
        id: 1,
        name: '张三',
        amount: 500.0,
        direction: GiftDirection.received,
        occasion: '生日',
        date: DateTime(2026, 3, 15),
        note: '蛋糕+红包',
        createdAt: DateTime(2026, 3, 16),
        updatedAt: DateTime(2026, 3, 16),
      );

      final map = gift.toMap();
      final restored = Gift.fromMap(map);

      expect(restored.id, gift.id);
      expect(restored.name, gift.name);
      expect(restored.amount, gift.amount);
      expect(restored.direction, gift.direction);
      expect(restored.occasion, gift.occasion);
      expect(restored.note, gift.note);
    });
  });
}
