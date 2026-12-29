import '../models/customer.dart';

class AppService {
  final List<Customer> _customers = [];

  List<Customer> get customers => _customers;

  Future<bool> sendOtp(String mobile) async {
    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    return true;
  }

  Future<bool> verifyOtp(String otp) async {
    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    // Temporary testing OTP.
    return otp == '123456';
  }

  Future<Customer> addCustomer({
    required String name,
    required String mobile,
    String? businessName,
    String? address,
    String? notes,
  }) async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    final customer = Customer(
      id: DateTime.now()
          .millisecondsSinceEpoch
          .toString(),
      name: name,
      mobile: mobile,
      businessName: businessName,
      address: address,
      notes: notes,
      balance: 0,
    );

    _customers.add(customer);

    return customer;
  }

  Future<void> giveCredit(
    Customer customer,
    double amount,
  ) async {
    await Future.delayed(
      const Duration(milliseconds: 200),
    );

    if (amount <= 0) {
      throw ArgumentError(
        'Credit amount must be greater than zero.',
      );
    }

    /*
      Balance calculation:

      Due ₹10,000
      Give Credit ₹5,000
      Balance = ₹15,000

      Advance ₹5,000
      Give Credit ₹3,000
      Balance = -₹2,000
      Advance remaining = ₹2,000

      Advance ₹5,000
      Give Credit ₹5,000
      Balance = ₹0
      Settled
    */

    customer.balance += amount;
  }

  Future<void> receivePayment(
    Customer customer,
    double amount,
  ) async {
    await Future.delayed(
      const Duration(milliseconds: 200),
    );

    if (amount <= 0) {
      throw ArgumentError(
        'Payment amount must be greater than zero.',
      );
    }

    /*
      Balance calculation:

      Due ₹10,000
      Receive ₹7,000
      Balance = ₹3,000
      Remaining Due = ₹3,000

      Due ₹10,000
      Receive ₹15,000
      Balance = -₹5,000
      Advance = ₹5,000

      No Due
      Receive ₹5,000
      Balance = -₹5,000
      Advance = ₹5,000
    */

    customer.balance -= amount;
  }
}