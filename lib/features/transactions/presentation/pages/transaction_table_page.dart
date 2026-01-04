import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/transaction.dart';
import '../blocs/transaction_bloc.dart';
import '../widgets/category_helper.dart';

class TransactionTablePage extends StatefulWidget {
  const TransactionTablePage({super.key});

  @override
  State<TransactionTablePage> createState() => _TransactionTablePageState();
}

class _TransactionTablePageState extends State<TransactionTablePage> {
  // Search & Filter State
  String _searchQuery = '';
  String _selectedType = 'Semua'; // Semua, Masuk, Keluar
  String? _selectedCategory; // Null for All

  // Sort State
  int _sortColumnIndex = 1; // Default sort by Date (Index 1)
  bool _sortAscending = false; // Default Newest first

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Transaction> _filterTransactions(List<Transaction> transactions) {
    return transactions.where((t) {
      // 1. Search
      if (_searchQuery.isNotEmpty) {
        if (!t.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
          return false;
        }
      }
      // 2. Type Filter
      if (_selectedType == 'Masuk' && t.isExpense) return false;
      if (_selectedType == 'Keluar' && !t.isExpense) return false;

      // 3. Category Filter
      if (_selectedCategory != null && t.category != _selectedCategory) {
        return false;
      }

      return true;
    }).toList();
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Tabel Transaksi",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        ),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TransactionError) {
            return Center(child: Text(state.message));
          } else if (state is TransactionLoaded) {
            final allTransactions = state.transactions;
            final categories = _getUniqueCategories(allTransactions);

            // Filter
            final filteredTransactions = _filterTransactions(allTransactions);

            // Sort
            _sortList(filteredTransactions);

            return Column(
              children: [
                // Filter & Search Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Search Bar
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: "Cari transaksi...",
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      // Filters Row
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            // Type Filter
                            _buildDropdownFilter(
                              value: _selectedType,
                              items: ['Semua', 'Masuk', 'Keluar'],
                              onChanged: (val) {
                                setState(() {
                                  _selectedType = val!;
                                });
                              },
                            ),
                            const SizedBox(width: 8),
                            // Category Filter
                            _buildCategoryDropdown(
                              categories: categories,
                              selected: _selectedCategory,
                              onChanged: (val) {
                                setState(() {
                                  _selectedCategory = val;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Table Content
                Expanded(
                  child: filteredTransactions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 64,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "Tidak ada data yang cocok",
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Theme(
                                data: Theme.of(
                                  context,
                                ).copyWith(dividerColor: Colors.grey[200]),
                                child: DataTable(
                                  sortColumnIndex: _sortColumnIndex,
                                  sortAscending: _sortAscending,
                                  headingTextStyle: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                  columns: [
                                    const DataColumn(label: Text('No')),
                                    DataColumn(
                                      label: const Text('Tanggal'),
                                      onSort: (columnIndex, ascending) =>
                                          _onSort(columnIndex, ascending),
                                    ),
                                    const DataColumn(label: Text('Keterangan')),
                                    const DataColumn(label: Text('Kategori')),
                                    const DataColumn(label: Text('Tipe')),
                                    DataColumn(
                                      label: const Text('Nominal'),
                                      numeric: true,
                                      onSort: (columnIndex, ascending) =>
                                          _onSort(columnIndex, ascending),
                                    ),
                                  ],
                                  rows: List<DataRow>.generate(
                                    filteredTransactions.length,
                                    (index) {
                                      final txn = filteredTransactions[index];
                                      return _buildDataRow(index, txn);
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _sortList(List<Transaction> list) {
    list.sort((a, b) {
      int compareResult = 0;
      switch (_sortColumnIndex) {
        case 1: // Date
          compareResult = (a.createdAt ?? DateTime(0)).compareTo(
            b.createdAt ?? DateTime(0),
          );
          break;
        case 5: // Amount
          compareResult = a.amount.compareTo(b.amount);
          break;
        default:
          compareResult = 0;
      }
      return _sortAscending ? compareResult : -compareResult;
    });
  }

  Set<String> _getUniqueCategories(List<Transaction> transactions) {
    return transactions.map((e) => e.category).toSet();
  }

  Widget _buildDropdownFilter({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          items: items.map((e) {
            return DropdownMenuItem(
              value: e,
              child: Text(e, style: const TextStyle(fontSize: 13)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown({
    required Set<String> categories,
    required String? selected,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected,
          hint: const Text("Kategori", style: TextStyle(fontSize: 13)),
          isDense: true,
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text("Semua Kategori", style: TextStyle(fontSize: 13)),
            ),
            ...categories.map((e) {
              return DropdownMenuItem(
                value: e,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CategoryHelper.getIcon(e),
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(e, style: const TextStyle(fontSize: 13)),
                  ],
                ),
              );
            }),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  DataRow _buildDataRow(int index, Transaction txn) {
    final dateFormat = DateFormat('dd MMM yyyy HH:mm');
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    return DataRow(
      cells: [
        DataCell(Text('${index + 1}')),
        DataCell(Text(dateFormat.format(txn.createdAt ?? DateTime.now()))),
        DataCell(Text(txn.title)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CategoryHelper.getIcon(txn.category),
                size: 16,
                color: CategoryHelper.getColor(txn.category),
              ),
              const SizedBox(width: 8),
              Text(
                txn.category,
                // overflow: TextOverflow.ellipsis, // DataTable doesn't like this without width
              ),
            ],
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: txn.isExpense
                  ? Colors.red.withOpacity(0.1)
                  : Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              txn.isExpense ? 'Keluar' : 'Masuk',
              style: TextStyle(
                color: txn.isExpense ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        DataCell(
          Text(
            currencyFormat.format(txn.amount),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: txn.isExpense ? Colors.red : Colors.green,
            ),
          ),
        ),
      ],
    );
  }
}
