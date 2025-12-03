class AccountItem {
  String title;
  int amount;
  String date;
  String time;

  AccountItem({
    required this.title,
    required this.amount,
    required this.date,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'amount': amount,
    'date': date,
    'time': time,
  };

  factory AccountItem.fromJson(Map<String, dynamic> json) {
    return AccountItem(
      title: json['title'],
      amount: json['amount'],
      date: json['date'],
      time: json['time'],
    );
  }
}
