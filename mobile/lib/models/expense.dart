import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class Expense {
  final int id;
  final double amountCfa;
  final DateTime expenseDate;
  final String category;
  final String label;
  final String? notes;
  final int? userId;
  final DateTime? createdAt;

  Expense({
    required this.id,
    required this.amountCfa,
    required this.expenseDate,
    required this.category,
    required this.label,
    this.notes,
    this.userId,
    this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: (json['id'] as num).toInt(),
      amountCfa: (json['amount_cfa'] as num).toDouble(),
      expenseDate: json['expense_date'] != null
          ? DateTime.parse(json['expense_date'] as String)
          : DateTime.now(),
      category: (json['category'] as String?) ?? 'other',
      label: (json['label'] as String?) ?? 'Dépense',
      notes: json['notes'] as String?,
      userId: (json['user_id'] as num?)?.toInt(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}

class ExpenseCategoryMeta {
  final String code;
  final String label;
  final IconData icon;
  final Color color;

  const ExpenseCategoryMeta({
    required this.code,
    required this.label,
    required this.icon,
    required this.color,
  });

  static const List<ExpenseCategoryMeta> all = [
    ExpenseCategoryMeta(
      code: 'feed',
      label: 'Alimentation & Fourrage',
      icon: LucideIcons.wheat,
      color: Color(0xFF15803D),
    ),
    ExpenseCategoryMeta(
      code: 'veterinary_products',
      label: 'Soins & Médicaments',
      icon: LucideIcons.syringe,
      color: Color(0xFF0369A1),
    ),
    ExpenseCategoryMeta(
      code: 'veterinary_fees',
      label: 'Vétérinaire',
      icon: LucideIcons.stethoscope,
      color: Color(0xFF1D4ED8),
    ),
    ExpenseCategoryMeta(
      code: 'labor',
      label: 'Salaires & Bergers',
      icon: LucideIcons.users,
      color: Color(0xFFB45309),
    ),
    ExpenseCategoryMeta(
      code: 'hygiene',
      label: 'Hygiène, Eau & Élec.',
      icon: LucideIcons.droplets,
      color: Color(0xFF0F766E),
    ),
    ExpenseCategoryMeta(
      code: 'equipment',
      label: 'Équipement & Enclos',
      icon: LucideIcons.wrench,
      color: Color(0xFF6D28D9),
    ),
    ExpenseCategoryMeta(
      code: 'transport',
      label: 'Transport & Livraison',
      icon: LucideIcons.truck,
      color: Color(0xFFC2410C),
    ),
    ExpenseCategoryMeta(
      code: 'animal_purchase',
      label: 'Achat d\'ovins Ladoum',
      icon: LucideIcons.award,
      color: Color(0xFFA16207),
    ),
    ExpenseCategoryMeta(
      code: 'other',
      label: 'Autres charges',
      icon: LucideIcons.receipt,
      color: Color(0xFF475569),
    ),
  ];

  static ExpenseCategoryMeta fromCode(String code) {
    for (final item in all) {
      if (item.code == code) return item;
    }
    return all.last;
  }
}
