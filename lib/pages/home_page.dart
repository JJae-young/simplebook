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

  void deleteItem(AccountItem item) async {
    items.remove(item);
    await AccountStorage.saveItems(items);
    setState(() {});
  }

  List<AccountItem> getItemsForSelectedDay() {
    if (selectedDay == null) return [];

    String date =
        "${selectedDay!.year}-${selectedDay!.month.toString().padLeft(2, '0')}-${selectedDay!.day.toString().padLeft(2, '0')}";

    return items.where((e) => e.date == date).toList();
  }

  int getMonthlyIncome() {
    String prefix =
        "${focusedDay.year}-${focusedDay.month.toString().padLeft(2, '0')}";

    return items
        .where((e) => e.amount > 0 && e.date.startsWith(prefix))
        .fold(0, (a, b) => a + b.amount);
  }

  int getMonthlyExpense() {
    String prefix =
        "${focusedDay.year}-${focusedDay.month.toString().padLeft(2, '0')}";

    return items
        .where((e) => e.amount < 0 && e.date.startsWith(prefix))
        .fold(0, (a, b) => a + b.amount);
  }

  // ------------------------ 모달 -----------------------
  void openAddDialog() {
    if (selectedDay == null) return;

    final titleController = TextEditingController();
    final amountController = TextEditingController();
    bool isIncome = true;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Add",
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) => const SizedBox(),
      transitionBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.2), end: Offset.zero)
                .animate(animation),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.75,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: StatefulBuilder(
                    builder: (context, setState) {
                      return SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${selectedDay!.year}-${selectedDay!.month.toString().padLeft(2, '0')}-${selectedDay!.day.toString().padLeft(2, '0')}",
                              style:
                              TextStyle(fontSize: 14, color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 8),
                            const Text("내역 추가",
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 20),

                            // 수입/지출 버튼
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ChoiceChip(
                                  label: const Text("수입"),
                                  selected: isIncome,
                                  selectedColor: Colors.green,
                                  labelStyle:
                                  const TextStyle(color: Colors.white),
                                  onSelected: (_) =>
                                      setState(() => isIncome = true),
                                ),
                                ChoiceChip(
                                  label: const Text("지출"),
                                  selected: !isIncome,
                                  selectedColor: Colors.red,
                                  labelStyle:
                                  const TextStyle(color: Colors.white),
                                  onSelected: (_) =>
                                      setState(() => isIncome = false),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            TextField(
                              controller: titleController,
                              decoration: const InputDecoration(
                                labelText: "내용",
                                border: OutlineInputBorder(),
                                filled: true,
                                fillColor: Color(0xffF5F5F5),
                              ),
                            ),
                            const SizedBox(height: 12),

                            TextField(
                              controller: amountController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: "금액",
                                border: OutlineInputBorder(),
                                filled: true,
                                fillColor: Color(0xffF5F5F5),
                              ),
                            ),

                            const SizedBox(height: 20),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("취소"),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    if (amountController.text.isEmpty) return;

                                    int money = int.parse(amountController.text);
                                    if (!isIncome) money = -money;

                                    String date =
                                        "${selectedDay!.year}-${selectedDay!.month.toString().padLeft(2, '0')}-${selectedDay!.day.toString().padLeft(2, '0')}";
                                    String time =
                                        "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}";

                                    addItem(AccountItem(
                                      title: titleController.text,
                                      amount: money,
                                      date: date,
                                      time: time,
                                    ));

                                    Navigator.pop(context);
                                  },
                                  child: const Text("추가"),
                                )
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ------------------------ UI -----------------------
  @override
  Widget build(BuildContext context) {
    int income = getMonthlyIncome();
    int expense = getMonthlyExpense();
    int profit = income + expense;

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: openAddDialog,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, size: 32),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 월 이동
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: () {
                      setState(() {
                        focusedDay =
                            DateTime(focusedDay.year, focusedDay.month - 1, 1);
                      });
                    },
                  ),
                  Text(
                    "${focusedDay.year}년 ${focusedDay.month}월",
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: () {
                      setState(() {
                        focusedDay =
                            DateTime(focusedDay.year, focusedDay.month + 1, 1);
                      });
                    },
                  ),
                ],
              ),
            ),

            // 요약 카드
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                        title: "수입",
                        amount: "+$income 원",
                        color: Colors.green),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SummaryCard(
                        title: "지출",
                        amount: "$expense 원",
                        color: Colors.red),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SummaryCard(
                        title: "손익",
                        amount: "$profit 원",
                        color: profit >= 0 ? Colors.blue : Colors.red),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 캘린더
            TableCalendar(
              locale: "ko_KR",
              firstDay: DateTime(2020),
              lastDay: DateTime(2030),
              focusedDay: focusedDay,
              selectedDayPredicate: (day) =>
                  isSameDay(selectedDay, day),
              onDaySelected: (day, focus) {
                setState(() {
                  selectedDay = day;
                  focusedDay = focus;
                });
              },
              headerVisible: false,
            ),

            const SizedBox(height: 10),

            // 날짜 텍스트
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  selectedDay == null
                      ? "날짜를 선택하세요"
                      : "${selectedDay!.month}월 ${selectedDay!.day}일 내역",
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (var item in getItemsForSelectedDay())
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DetailCard(
                        title: item.title,
                        amount: "${item.amount}원",
                        time: item.time,
                        bgColor: item.amount > 0
                            ? Colors.green.shade100
                            : Colors.red.shade100,
                        amountColor: item.amount > 0
                            ? Colors.green
                            : Colors.red,
                        onDelete: () => deleteItem(item),
                      ),
                    )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
