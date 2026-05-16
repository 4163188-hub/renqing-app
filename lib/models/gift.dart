enum GiftDirection { sent, received }

class _Sentinel {
  const _Sentinel();
}

class Gift {
  static const _sentinel = _Sentinel();

  final int? id;
  final String name;
  final double amount;
  final GiftDirection direction;
  final String occasion;
  final DateTime date;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  Gift({
    this.id,
    required this.name,
    required this.amount,
    required this.direction,
    required this.occasion,
    required this.date,
    this.note,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Gift copyWith({
    int? id,
    String? name,
    double? amount,
    GiftDirection? direction,
    String? occasion,
    DateTime? date,
    Object? note = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Gift(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      direction: direction ?? this.direction,
      occasion: occasion ?? this.occasion,
      date: date ?? this.date,
      note: identical(note, _sentinel) ? this.note : note as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'amount': amount,
      'direction': direction.index,
      'occasion': occasion,
      'date': date.toIso8601String().substring(0, 10),
      'note': note,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Gift.fromMap(Map<String, dynamic> map) {
    return Gift(
      id: map['id'] as int?,
      name: map['name'] as String,
      amount: (map['amount'] as num).toDouble(),
      direction: GiftDirection.values[map['direction'] as int],
      occasion: map['occasion'] as String,
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
