// models/treasury_models.dart
class Voucher {
  final String party;
  final double amount;
  final String date;
  Voucher({required this.party, required this.amount, required this.date});
}

class Cashbox {
  final String name;
  final double balance;
  Cashbox({required this.name, required this.balance});
}

class BankAccount {
  final String bankName;
  final String iban;
  final double balance;
  BankAccount({required this.bankName, required this.iban, required this.balance});
}

class Cheque {
  final String party;
  final double amount;
  final String dueDate;
  final String direction; // 'in' | 'out'
  Cheque({required this.party, required this.amount, required this.dueDate,
      required this.direction});
}

class Discount {
  final String name;
  final double percent;
  Discount({required this.name, required this.percent});
}
