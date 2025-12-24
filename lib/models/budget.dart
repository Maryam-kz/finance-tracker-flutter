class Budget {
  final int? id;
  final int categoryId;
  final String categoryName; // For UI
  final double amount;
  final double spent;
  final int month; // 1-12
  final int year;

  Budget({
    this.id,
    required this.categoryId,
    required this.categoryName,
    required this.amount,
    this.spent = 0,
    required this.month,
    required this.year,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'amount': amount,
      'month': month,
      'year': year,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map, String categoryName, double spent) {
    return Budget(
      id: map['id'],
      categoryId: map['category_id'],
      amount: map['amount'],
      month: map['month'],
      year: map['year'],
      categoryName: categoryName,
      spent: spent,
    );
  }
}
