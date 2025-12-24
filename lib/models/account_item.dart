class AccountItem {
  String title;     // 메모/내용(사용자 입력)
  String category;  // 카테고리 (식비/월급 등)
  int amount;       // 수입 + / 지출 -
  String date;      // yyyy-MM-dd
  String time;      // HH:mm

  AccountItem({
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'amount': amount,
        'date': date,
        'time': time,
      };

  factory AccountItem.fromJson(Map<String, dynamic> json) {
    return AccountItem(
      title: (json['title'] ?? '') as String,
      category: (json['category'] ?? '기타') as String,
      amount: (json['amount'] ?? 0) as int,
      date: (json['date'] ?? '') as String,
      time: (json['time'] ?? '') as String,
    );
  }
}
