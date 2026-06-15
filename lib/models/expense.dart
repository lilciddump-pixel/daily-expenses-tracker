class Expense {
  const Expense({
    required this.id,
    required this.userEmail,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.notes,
  });

  final String id;
  final String userEmail;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final String notes;

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      userEmail: json['userEmail'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userEmail': userEmail,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }
}
