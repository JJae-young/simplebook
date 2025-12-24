import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/account_item.dart';
import '../services/account_storage.dart';
import '../widgets/detail_card.dart';
import '../widgets/summary_card.dart';

enum AddStep { typeSelect, categorySelect, amountInput }

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;

  List<AccountItem> items = [];

  // 카테고리
  final List<Map<String, dynamic>> expenseCategories = const [
    {"name": "식비", "icon": Icons.restaurant},
    {"name": "교통비", "icon": Icons.directions_bus},
    {"name": "쇼핑", "icon": Icons.shopping_bag},
    {"name": "문화생활", "icon": Icons.movie},
    {"name": "통신비", "icon": Icons.phone_android},
    {"name": "공과금", "icon": Icons.lightbulb},
    {"name": "기타", "icon": Icons.more_horiz},
  ];

  final List<Map<String, dynamic>> incomeCategories = const [
    {"name": "월급", "icon": Icons.payments},
    {"name": "용돈", "icon": Icons.card_giftcard},
    {"name": "부수입", "icon": Icons.work},
    {"name": "기타", "icon": Icons.more_horiz},
  ];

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
    final date =
        "${selectedDay!.year}-${selectedDay!.month.toString().padLeft(2, '0')}-${selectedDay!.day.toString().padLeft(2, '0')}";
    return items.where((e) => e.date == date).toList();
  }

  int getMonthlyIncome() {
    final prefix =
        "${focusedDay.year}-${focusedDay.month.toString().padLeft(2, '0')}";
    return items
        .where((e) => e.amount > 0 && e.date.startsWith(prefix))
        .fold(0, (a, b) => a + b.amount);
  }

  int getMonthlyExpense() {
    final prefix =
        "${focusedDay.year}-${focusedDay.month.toString().padLeft(2, '0')}";
    return items
        .where((e) => e.amount < 0 && e.date.startsWith(prefix))
        .fold(0, (a, b) => a + b.amount);
  }

  // ------------------------ 멀티 스텝 모달 -----------------------
  void openAddDialog() {
    if (selectedDay == null) return;

    AddStep step = AddStep.typeSelect;
    bool isIncome = true;
    String? selectedCategory;

    final amountController = TextEditingController();
    final memoController = TextEditingController();

    void goTo(AddStep s) {
      step = s;
    }

    String selectedDateText() =>
        "${selectedDay!.year}-${selectedDay!.month.toString().padLeft(2, '0')}-${selectedDay!.day.toString().padLeft(2, '0')}";

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Add",
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => const SizedBox(),
      transitionBuilder: (_, animation, __, ___) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.12), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: StatefulBuilder(
                  builder: (context, setState) {
                    // 상단 토글(지출/수입) - Step2/Step3에서 즉시 변경 가능
                    Widget topTypeToggle() {
                      final onExpense = !isIncome;
                      final onIncome = isIncome;

                      return Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                isIncome = false;
                                selectedCategory = null;
                                goTo(AddStep.categorySelect);
                                setState(() {});
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: onExpense ? Colors.red.withOpacity(0.12) : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: onExpense ? Colors.red : Colors.transparent,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.arrow_downward,
                                        color: onExpense ? Colors.red : Colors.black54, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      "지출",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: onExpense ? Colors.red : Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                isIncome = true;
                                selectedCategory = null;
                                goTo(AddStep.categorySelect);
                                setState(() {});
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: onIncome ? Colors.green.withOpacity(0.12) : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: onIncome ? Colors.green : Colors.transparent,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.arrow_upward,
                                        color: onIncome ? Colors.green : Colors.black54, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      "수입",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: onIncome ? Colors.green : Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    Widget buildStep() {
                      // STEP 1: 타입 선택
                      if (step == AddStep.typeSelect) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(selectedDateText(),
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                            const SizedBox(height: 8),
                            const Text("내역 추가",
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 18),
                            const Text("어떤 내역을 추가할까요?",
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _typeCard(
                                    icon: Icons.arrow_downward,
                                    title: "지출",
                                    subtitle: "지출 항목 추가",
                                    color: Colors.red,
                                    onTap: () {
                                      isIncome = false;
                                      goTo(AddStep.categorySelect);
                                      setState(() {});
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _typeCard(
                                    icon: Icons.arrow_upward,
                                    title: "수입",
                                    subtitle: "수입 항목 추가",
                                    color: Colors.green,
                                    onTap: () {
                                      isIncome = true;
                                      goTo(AddStep.categorySelect);
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      }

                      // STEP 2: 카테고리 선택
                      if (step == AddStep.categorySelect) {
                        final categories = isIncome ? incomeCategories : expenseCategories;

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    goTo(AddStep.typeSelect);
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.arrow_back),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "카테고리 선택",
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            topTypeToggle(),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: categories.map((c) {
                                return _categoryTile(
                                  icon: c["icon"] as IconData,
                                  label: c["name"] as String,
                                  onTap: () {
                                    selectedCategory = c["name"] as String;
                                    goTo(AddStep.amountInput);
                                    setState(() {});
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        );
                      }

                      // STEP 3: 금액 입력
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  goTo(AddStep.categorySelect);
                                  setState(() {});
                                },
                                icon: const Icon(Icons.arrow_back),
                              ),
                              const SizedBox(width: 6),
                              const Text("금액 입력",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          topTypeToggle(),
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              "선택된 카테고리: ${selectedCategory ?? '-'}",
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: amountController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "금액",
                              filled: true,
                              fillColor: Color(0xffF5F5F5),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: memoController,
                            decoration: const InputDecoration(
                              labelText: "메모(선택)",
                              filled: true,
                              fillColor: Color(0xffF5F5F5),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("취소"),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (selectedCategory == null) return;
                                    if (amountController.text.trim().isEmpty) return;

                                    final parsed = int.tryParse(amountController.text.trim());
                                    if (parsed == null) return;

                                    int money = parsed;
                                    if (!isIncome) money = -money;

                                    final date =
                                        "${selectedDay!.year}-${selectedDay!.month.toString().padLeft(2, '0')}-${selectedDay!.day.toString().padLeft(2, '0')}";
                                    final time =
                                        "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}";

                                    addItem(AccountItem(
                                      title: memoController.text.trim(),
                                      category: selectedCategory!,
                                      amount: money,
                                      date: date,
                                      time: time,
                                    ));

                                    Navigator.pop(context);
                                  },
                                  child: const Text("추가"),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    }

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(18),
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.75,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: SingleChildScrollView(child: buildStep()),
                    );
                  },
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
    final income = getMonthlyIncome();
    final expense = getMonthlyExpense();
    final profit = income + expense;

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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: () {
                      setState(() {
                        focusedDay = DateTime(focusedDay.year, focusedDay.month - 1, 1);
                      });
                    },
                  ),
                  Text(
                    "${focusedDay.year}년 ${focusedDay.month}월",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: () {
                      setState(() {
                        focusedDay = DateTime(focusedDay.year, focusedDay.month + 1, 1);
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
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SummaryCard(
                      title: "지출",
                      amount: "$expense 원",
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SummaryCard(
                      title: "손익",
                      amount: "$profit 원",
                      color: profit >= 0 ? Colors.blue : Colors.red,
                    ),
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
              selectedDayPredicate: (day) => isSameDay(selectedDay, day),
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
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final item in getItemsForSelectedDay())
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DetailCard(
                        category: item.category,
                        title: item.title,
                        amount: "${item.amount}원",
                        time: item.time,
                        bgColor: item.amount > 0
                            ? Colors.green.shade100
                            : Colors.red.shade100,
                        amountColor: item.amount > 0 ? Colors.green : Colors.red,
                        onDelete: () => deleteItem(item),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- 모달 UI 조각들 ----------
  Widget _typeCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(title, style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 16)),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _categoryTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 92,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
