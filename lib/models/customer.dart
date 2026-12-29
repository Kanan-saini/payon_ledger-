class Customer {
  final String id;
  final String name;
  final String mobile;
  final String? businessName;
  final String? address;
  final String? notes;

  double balance;

  Customer({
    required this.id,
    required this.name,
    required this.mobile,
    this.businessName,
    this.address,
    this.notes,
    this.balance = 0,
  });

  // Customer owes us.
  double get due {
    return balance > 0 ? balance : 0;
  }

  // We owe customer / customer has paid extra.
  double get advance {
    return balance < 0 ? balance.abs() : 0;
  }

  bool get hasDue {
    return balance > 0;
  }

  bool get hasAdvance {
    return balance < 0;
  }

  bool get isSettled {
    return balance == 0;
  }
}