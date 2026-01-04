import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/transaction.dart';
import 'category_helper.dart';

class StatisticsSection extends StatefulWidget {
  final List<Transaction> transactions;

  const StatisticsSection({super.key, required this.transactions});

  @override
  State<StatisticsSection> createState() => _StatisticsSectionState();
}

class _StatisticsSectionState extends State<StatisticsSection> {
  String _selectedPeriod = 'Bulanan'; // Harian, Bulanan, Tahunan
  String _selectedType = 'Pengeluaran'; // Pemasukan, Pengeluaran
  DateTime _selectedDate = DateTime.now();

  List<Transaction> _filterTransactions() {
    return widget.transactions.where((t) {
      if (t.createdAt == null) return false;

      // 1. Filter Type
      bool matchesType = false;
      if (_selectedType == 'Pengeluaran') {
        matchesType = t.isExpense;
      } else {
        matchesType = !t.isExpense;
      }
      if (!matchesType) return false;

      // 2. Filter Date
      switch (_selectedPeriod) {
        case 'Harian':
          return t.createdAt!.year == _selectedDate.year &&
              t.createdAt!.month == _selectedDate.month &&
              t.createdAt!.day == _selectedDate.day;
        case 'Bulanan':
          return t.createdAt!.year == _selectedDate.year &&
              t.createdAt!.month == _selectedDate.month;
        case 'Tahunan':
          return t.createdAt!.year == _selectedDate.year;
        default:
          return false;
      }
    }).toList();
  }

  Map<String, int> _groupData(List<Transaction> data) {
    final Map<String, int> grouped = {};
    for (var t in data) {
      if (grouped.containsKey(t.category)) {
        grouped[t.category] = grouped[t.category]! + t.amount;
      } else {
        grouped[t.category] = t.amount;
      }
    }
    return grouped;
  }

  String _formatRupiah(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  void _changeDate(int offset) {
    setState(() {
      switch (_selectedPeriod) {
        case 'Harian':
          _selectedDate = _selectedDate.add(Duration(days: offset));
          break;
        case 'Bulanan':
          // Add months safely
          _selectedDate = DateTime(
            _selectedDate.year,
            _selectedDate.month + offset,
            _selectedDate.day,
          );
          break;
        case 'Tahunan':
          _selectedDate = DateTime(
            _selectedDate.year + offset,
            _selectedDate.month,
            _selectedDate.day,
          );
          break;
      }
    });
  }

  String _getTextDateRange() {
    switch (_selectedPeriod) {
      case 'Harian':
        return DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate);
      case 'Bulanan':
        return DateFormat('MMMM yyyy', 'id_ID').format(_selectedDate);
      case 'Tahunan':
        return DateFormat('yyyy', 'id_ID').format(_selectedDate);
      default:
        return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredData = _filterTransactions();
    final groupedData = _groupData(filteredData);
    final totalAmount = groupedData.values.fold(0, (sum, item) => sum + item);

    return Container(
      color: const Color(0xFFF1F3F6),
      child: Column(
        children: [
          // 1. Period Selector (Tabs)
          Container(
            margin: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: ['Harian', 'Bulanan', 'Tahunan'].map((period) {
                final isSelected = _selectedPeriod == period;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPeriod = period),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF4361EE)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          period,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // 2. Type Filter & Date Navigator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Column(
              children: [
                // Type Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTypeButton('Pengeluaran', Colors.redAccent),
                    const SizedBox(width: 12),
                    _buildTypeButton('Pemasukan', Colors.green),
                  ],
                ),
                const SizedBox(height: 16),

                // Date Navigator
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => _changeDate(-1),
                      icon: const Icon(Icons.chevron_left),
                      color: Colors.grey[700],
                    ),
                    Text(
                      _getTextDateRange(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _changeDate(1),
                      icon: const Icon(Icons.chevron_right),
                      color: Colors.grey[700],
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (filteredData.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.pie_chart_outline,
                      size: 48,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Belum ada data ${_selectedType.toLowerCase()}",
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            // Chart
            SizedBox(
              height: 200,
              child: Stack(
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 0,
                      centerSpaceRadius: 40,
                      sections: groupedData.entries.map((entry) {
                        final percentage = (entry.value / totalAmount) * 100;
                        return PieChartSectionData(
                          color: CategoryHelper.getColor(entry.key),
                          value: entry.value.toDouble(),
                          title: '${percentage.toStringAsFixed(0)}%',
                          radius: 50,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  Center(
                    child: Text(
                      "Total\n${_formatRupiah(totalAmount)}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: groupedData.entries.map((entry) {
                  final percentage = (entry.value / totalAmount) * 100;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: CategoryHelper.getColor(
                              entry.key,
                            ).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            CategoryHelper.getIcon(entry.key),
                            color: CategoryHelper.getColor(entry.key),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "${percentage.toStringAsFixed(1)}%",
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _formatRupiah(entry.value),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _selectedType == 'Pengeluaran'
                                ? Colors.redAccent
                                : Colors.green,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: 100), // Bottom padding
        ],
      ),
    );
  }

  Widget _buildTypeButton(String type, Color color) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          type,
          style: TextStyle(
            color: isSelected ? color : Colors.grey[600],
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
