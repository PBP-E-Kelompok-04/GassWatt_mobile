class ReusableItemSurvey {
  const ReusableItemSurvey({
    this.id,
    required this.itemType,
    required this.quantity,
    required this.usesPerWeek,
    this.notes,
    this.dailyEmissionCo2 = 0,
  });

  static const itemChoices = {
    'botol_minum': 'Botol Minum',
    'tote_bag': 'Tote Bag',
    'kotak_makan': 'Kotak Makan',
    'alat_makan': 'Alat Makan',
  };

  final String? id;
  final String itemType;
  final int quantity;
  final int usesPerWeek;
  final String? notes;
  final double dailyEmissionCo2;

  String get label => itemChoices[itemType] ?? itemType;

  factory ReusableItemSurvey.fromJson(Map<String, dynamic> json) {
    return ReusableItemSurvey(
      id: json['id']?.toString(),
      itemType: json['item_type'] as String? ?? 'botol_minum',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      usesPerWeek: (json['uses_per_week'] as num?)?.toInt() ?? 1,
      notes: json['notes'] as String?,
      dailyEmissionCo2: _toDouble(json['daily_emission_co2']),
    );
  }

  Map<String, dynamic> toJson() => {
        'item_type': itemType,
        'quantity': quantity,
        'uses_per_week': usesPerWeek,
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
      };
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}