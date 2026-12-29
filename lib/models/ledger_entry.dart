enum LedgerEntryType {
  credit,
  payment,
}

class LedgerEntry {
  final String id;
  final String customerId;
  final LedgerEntryType type;
  final double amount;
  final String? description;
  final String? referenceNumber;
  final DateTime? dueDate;
  final DateTime createdAt;

  LedgerEntry({
    required this.id,
    required this.customerId,
    required this.type,
    required this.amount,
    this.description,
    this.referenceNumber,
    this.dueDate,
    required this.createdAt,
  });
}