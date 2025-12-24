class TransactionFilter {
  String searchQuery;
  String? type; // 'income', 'expense', or null
  int? categoryId;
  DateTime? startDate;
  DateTime? endDate;
  bool sortByAmount; // true = amount, false = date
  bool ascending;

  TransactionFilter({
    this.searchQuery = '',
    this.type,
    this.categoryId,
    this.startDate,
    this.endDate,
    this.sortByAmount = false,
    this.ascending = false,
  });
}
