import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/account_item.dart';
import '../services/account_storage.dart';
import '../widgets/detail_card.dart';
import '../widgets/summary_card.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;

  List<AccountItem> items = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    items = await AccountStorage.loadItems();
    setState(() {});
  }

  void addItem(AccountItem item) async {
    items.add(item);
    await AccountStorage.saveItems(items);
    setState(() {});
  }

  List<AccountItem> getItemsForSelectedDay() {
    if (selectedDay == null) return [];
    String date = "${selectedDay!.year}-${selectedDay!.month.toString().padLeft(2, '0')}-${selectedDay!.day.toString().padLeft(2, '0')}";

    return items.where((e) => e.date == date).toList();
  }

  // 월간 통계 계산
  int getMonthlyIncome() {
    return items
        .where((e) => e.amount > 0 && e.date.startsWith("${focusedDay.year}-${focusedDay.month.toString().padLeft(2, '0')}"))
        .fold(0, (sum, e) => sum + e.amount);
  }

  int getMonthlyExpense() {
    return items
        .where((e) => e.amount < 0 && e.date.startsWith("${focusedDay.year}-${focusedDay.month.toString().padLeft(2, '0')}"))
        .fold(0, (sum, e) => sum + e.amount);
  }

  @override
  Widget build(BuildContext context) {
    int income = getMonthlyIncome();
    int expense = getMonthlyExpense();
    int profit = income + expense;

    return Scaffold(
      backgroundColor: Colors.white,

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SizedBox(
          height: 55,
          child: ElevatedButton(
            onPressed: () => openAddDialog(context),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              backgroundColor: Colors.blue,
            ),
            child: Text("+", style: TextStyle(fontSize: 28)),
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // Month header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        focusedDay = DateTime(focusedDay.year, focusedDay.month - 1, 1);
                      });
                    },
                    icon: Icon(Icons.arrow_back_ios),
                  ),
                  Text(
                    "${focusedDay.year}년 ${focusedDay.month}월",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        focusedDay = DateTime(focusedDay.year, focusedDay.month + 1, 1);
                      });
                    },
                    icon: Icon(Icons.arrow_forward_ios),
                  ),
                ],
              ),
            ),

            // Summary cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(child: SummaryCard(title: "수입", amount: "+${income}원", color: Colors.green)),
                  SizedBox(width: 10),
                  Expanded(child: SummaryCard(title: "지출", amount: "${expense}원", color: Colors.red)),
                  SizedBox(width: 10),
                  Expanded(child: SummaryCard(title: "손익", amount: "${profit}원", color: profit >= 0 ? Colors.blue : Colors.red)),
                ],
              ),
            ),

            SizedBox(height: 10),

            // Calendar
            TableCalendar(
              locale: 'ko_KR',
              focusedDay: focusedDay,
              firstDay: DateTime(2020),
              lastDay: DateTime(2030),
              selectedDayPredicate: (day) => isSameDay(day, selectedDay),
              onDaySelected: (select, focus) {
                setState(() {
                  selectedDay = select;
                  focusedDay = focus;
                });
              },
              headerVisible: false,
            ),

            SizedBox(height: 10),

            // Daily Details
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  selectedDay == null
                      ? "날짜를 선택하세요"
                      : "${selectedDay!.month}월 ${selectedDay!.day}일 내역",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            SizedBox(height: 10),

            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 20),
                children: getItemsForSelectedDay().map((item) {
                  bool isIncome = item.amount > 0;
                  return Column(
                    children: [
                      DetailCard(
                        title: item.title,
                        amount: "${item.amount}원",
                        bgColor: isIncome ? Colors.green.shade100 : Colors.red.shade100,
                        amountColor: isIncome ? Colors.green : Colors.red,
                      ),
                      SizedBox(height: 10),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 추가 입력 다이얼로그
  void openAddDialog(BuildContext context) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("지출/수입 추가"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: InputDecoration(labelText: "내용")),
              TextField(controller: amountController, decoration: InputDecoration(labelText: "금액(예: -15000 또는 50000)"), keyboardType: TextInputType.number),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text("취소")),
            TextButton(
              onPressed: () {
                if (selectedDay != null && amountController.text.isNotEmpty) {
                  String date = "${selectedDay!.year}-${selectedDay!.month.toString().padLeft(2, '0')}-${selectedDay!.day.toString().padLeft(2, '0')}";
                  String time = "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}";

                  addItem(AccountItem(
                    title: titleController.text,
                    amount: int.parse(amountController.text),
                    date: date,
                    time: time,
                  ));

                  Navigator.pop(context);
                }
              },
              child: Text("추가"),
            ),
          ],
        );
      },
    );
  }
}
