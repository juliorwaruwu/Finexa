import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:finexa/providers/expense_provider.dart';

class SummaryPage extends StatefulWidget {
  const SummaryPage({super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  int selectedTab = 0; // 0 = Daily, 1 = ByCategory

  void nextMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + 1);
    });
  }

  void previousMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<ExpenseProvider>(context);

    final daysInMonth =
        DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;

    final daily = List.generate(daysInMonth, (i) {
      return prov.totalForDay(selectedMonth.year, selectedMonth.month, i + 1);
    });

    final maxY =
        daily.isEmpty ? 100 : daily.reduce((a, b) => a > b ? a : b) * 1.4;

    final categoryTotals =
        prov.categoryTotals(selectedMonth.year, selectedMonth.month);

    final top = prov.topCategory(selectedMonth.year, selectedMonth.month);
    final busy = prov.busiestDay(selectedMonth.year, selectedMonth.month);

    return Scaffold(
      backgroundColor: const Color(0xffF1F3F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- PAGE TITLE ----------
              const Text(
                "Summary",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),

              const SizedBox(height: 20),

              // ---------- MONTH PICKER ----------
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _circleButton(Icons.arrow_back_ios, previousMonth),
                    Text(
                      "${_monthName(selectedMonth.month)} ${selectedMonth.year}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    _circleButton(Icons.arrow_forward_ios, nextMonth),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ---------- TAB SWITCHER ----------
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Row(
                  children: [
                    _tabButton("Daily", 0),
                    _tabButton("By Category", 1),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // ---------- SELECTED TAB ----------
              selectedTab == 0
                  ? _buildDailyTab(
                      prov, daily, maxY, daysInMonth, top, busy)
                  : _buildCategoryTab(categoryTotals),
            ],
          ),
        ),
      ),
    );
  }

  // ================== DAILY TAB ==================
  Widget _buildDailyTab(prov, daily, maxY, daysInMonth, top, busy) {
    return Column(
      children: [
        // ---------- DAILY CARD ----------
        _fancyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Daily Spending",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                "\Rp${prov.totalForMonth(selectedMonth.year, selectedMonth.month).toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade600,
                ),
              ),

              const SizedBox(height: 4),
              Row(
                children: const [
                  Text("This Month • ",
                      style: TextStyle(color: Colors.grey)),
                  Text("↑ 5.2%",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      )),
                ],
              ),

              const SizedBox(height: 20),

              // ---------- BAR CHART ----------
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 5,
                          getTitlesWidget: (value, meta) {
                            int day = value.toInt() + 1;
                            if (day < 1 || day > daysInMonth) {
                              return const SizedBox();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                "$day",
                                style: const TextStyle(fontSize: 11),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    maxY: maxY,
                    barGroups: List.generate(daysInMonth, (i) {
                      final y = daily[i];
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: y,
                            width: 10,
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.green.shade400,
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: maxY,
                              color: Colors.green.shade100.withOpacity(.4),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              child: _infoCard(
                title: "Top Category",
                subtitle: top["category"] ?? "-",
                amount: "\Rp${(top["amount"] ?? 0).toStringAsFixed(2)}",
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _infoCard(
                title: "Busiest Day",
                subtitle: busy["dayLabel"] ?? "-",
                amount: "\Rp${(busy["amount"] ?? 0).toStringAsFixed(2)}",
                color: Colors.green.shade50,
              ),
            ),
          ],
        ),

        const SizedBox(height: 40),
      ],
    );
  }

  // ================== CATEGORY TAB ==================
  Widget _buildCategoryTab(Map<String, double> categoryTotals) {
    final total =
        categoryTotals.values.fold(0.0, (sum, item) => sum + item);

    const catColors = [
      Color(0xff4CAF50),
      Color(0xff66BB6A),
      Color(0xff81C784),
      Color(0xffA5D6A7),
      Color(0xffC8E6C9),
    ];

    return _fancyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Spending by Category",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 20),

          // ---------- PIE CHART ----------
          SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 55,
                sections: List.generate(categoryTotals.length, (i) {
                  final category = categoryTotals.keys.toList()[i];
                  final amount = categoryTotals.values.toList()[i];
                  final percent = amount / total * 100;

                  return PieChartSectionData(
                    value: amount,
                    radius: 58,
                    title: "${percent.toStringAsFixed(1)}%",
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    color: catColors[i % catColors.length],
                  );
                }),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ---------- LIST ----------
          Column(
            children: List.generate(categoryTotals.length, (i) {
              final category = categoryTotals.keys.toList()[i];
              final amount = categoryTotals.values.toList()[i];

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: catColors[i % catColors.length],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        category,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      "\Rp${amount.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  ],
                ),
              );
            }),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // ================== UI HELPERS ==================
  Widget _fancyCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.9),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            offset: const Offset(0, 10),
            color: Colors.black.withOpacity(0.05),
          )
        ],
      ),
      child: child,
    );
  }

  Widget _circleButton(IconData icon, Function() onTap) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        backgroundColor: Colors.green.shade100,
        radius: 20,
        child: Icon(icon, color: Colors.green.shade700, size: 18),
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final active = selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 42,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
            boxShadow: active
                ? [
                    BoxShadow(
                      blurRadius: 8,
                      color: Colors.black.withOpacity(0.1),
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: active ? Colors.green.shade700 : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required String subtitle,
    required String amount,
    Color? color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            offset: const Offset(0, 5),
            color: Colors.black.withOpacity(0.05),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int m) {
    const names = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December"
    ];
    return names[m - 1];
  }
}
