import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../blocs/transaction_bloc.dart';

import '../../domain/entities/transaction.dart';
import '../../../../core/theme/app_colors.dart';

import '../widgets/category_helper.dart';
import 'wallet_page.dart';
import '../../../../features/profile/presentation/pages/profile_page.dart';
import '../../../../features/goals/presentation/pages/goals_page.dart';
import '../widgets/statistics_section.dart';
import '../widgets/add_transaction_dialog.dart';
import 'transaction_table_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _username = "User";
  bool _isSaldoVisible = true;
  String _currentFilter = 'Semua'; // Semua, Masuk, Keluar

  // Filter Variables
  String? _searchQuery;
  int? _selectedWalletId;

  // Chart State
  bool _showChart = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    context.read<TransactionBloc>().add(GetTransactionEvent());
    // Set Status Bar Color to match header
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? 'Mahasiswa';
      _isSaldoVisible = prefs.getBool('is_saldo_visible') ?? true;
    });
  }

  Future<void> _toggleSaldo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isSaldoVisible = !_isSaldoVisible;
    });
    await prefs.setBool('is_saldo_visible', _isSaldoVisible);
  }

  List<Transaction> _applyFilters(List<Transaction> data) {
    var filtered = data;

    // 1. Filter Type (Tabs Replacement)
    if (_currentFilter == 'Masuk') {
      filtered = filtered.where((e) => !e.isExpense).toList();
    } else if (_currentFilter == 'Keluar') {
      filtered = filtered.where((e) => e.isExpense).toList();
    }

    // 2. Search
    if (_searchQuery != null && _searchQuery!.isNotEmpty) {
      filtered = filtered
          .where(
            (e) => e.title.toLowerCase().contains(_searchQuery!.toLowerCase()),
          )
          .toList();
    }

    // 3. Wallet
    if (_selectedWalletId != null) {
      filtered = filtered
          .where((e) => e.walletId == _selectedWalletId)
          .toList();
    }

    // Sort by Date Descending
    filtered.sort(
      (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
        a.createdAt ?? DateTime.now(),
      ),
    );

    return filtered;
  }

  String _formatRupiah(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(amount);
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "-";
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final checkDate = DateTime(date.year, date.month, date.day);

    if (checkDate == today) {
      return "Hari Ini, ${DateFormat('d MMM').format(date)}";
    } else if (checkDate == yesterday) {
      return "Kemarin, ${DateFormat('d MMM').format(date)}";
    }
    return DateFormat('d MMMM yyyy').format(date);
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddTransactionDialog(),
    );
  }

  // Grid Menu Actions
  void _onMenuAction(String action, TransactionState state) {
    setState(() {
      _showChart = false; // Reset chart view when changing filters usually

      switch (action) {
        case 'Phone':
        case 'Data':
        case 'Games':
        case 'BPJS':
        case 'PLN':
        case 'WEB':
        case 'Invest':
        case 'Other':
          // These are placeholders from the design image.
          // Mapping them to our actual features:
          break;

        // Mapping Design Icons to Actual Features
        case 'Semua':
          _currentFilter = 'Semua';
          break;
        case 'Pemasukan':
          _currentFilter = 'Masuk';
          break;
        case 'Pengeluaran':
          _currentFilter = 'Keluar';
          break;
        case 'Statistik':
          _showChart = true; // Toggle Chart View
          break;
        case 'Impian':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const GoalsPage()),
          );
          break;
        case 'Profil':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfilePage()),
          ).then((_) => _loadPreferences());
          break;
      }
    });
  }

  int _calculateMonthlyIncome(List<Transaction> transactions) {
    final now = DateTime.now();
    int income = 0;
    for (var t in transactions) {
      if (t.createdAt != null &&
          t.createdAt!.year == now.year &&
          t.createdAt!.month == now.month) {
        if (_selectedWalletId == null || t.walletId == _selectedWalletId) {
          if (!t.isExpense) {
            income += t.amount;
          }
        }
      }
    }
    return income;
  }

  int _calculateMonthlyExpense(List<Transaction> transactions) {
    final now = DateTime.now();
    int expense = 0;
    for (var t in transactions) {
      if (t.createdAt != null &&
          t.createdAt!.year == now.year &&
          t.createdAt!.month == now.month) {
        if (_selectedWalletId == null || t.walletId == _selectedWalletId) {
          if (t.isExpense) {
            expense += t.amount;
          }
        }
      }
    }
    return expense;
  }

  @override
  Widget build(BuildContext context) {
    const blueGradient = AppColors.primaryGradient;

    return Scaffold(
      backgroundColor: AppColors.background, // Light grey background for body
      body: BlocConsumer<TransactionBloc, TransactionState>(
        listener: (context, state) {
          if (state is TransactionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          int currentBalance = 0;
          List<Transaction> transactions = [];

          if (state is TransactionLoaded) {
            transactions = state.transactions;
            // Calculate Total Balance (Always based on ALL valid transactions, possibly filtered by wallet)
            // If we want Global Balance, we ignore wallet filter, but usually users want to see balance of selected wallet
            for (var t in transactions) {
              if (_selectedWalletId == null ||
                  t.walletId == _selectedWalletId) {
                currentBalance += t.isExpense ? -t.amount : t.amount;
              }
            }
          }

          final displayList = _applyFilters(transactions);

          return Stack(
            children: [
              // Background Color
              Container(color: AppColors.primary),

              CustomScrollView(
                slivers: [
                  // 1. Header Section (Blue)
                  SliverToBoxAdapter(
                    child: Container(
                      decoration: const BoxDecoration(gradient: blueGradient),
                      padding: const EdgeInsets.fromLTRB(24, 60, 24, 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Bar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Hello, $_username",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Kelola keuanganmu sekarang!",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.8),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const ProfilePage(),
                                    ),
                                  ).then((_) => _loadPreferences());
                                },
                                child: CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Colors.white.withOpacity(
                                    0.2,
                                  ),
                                  child: const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            "Keuanganmu Saat ini",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Balance
                          Row(
                            children: [
                              Text(
                                _isSaldoVisible
                                    ? _formatRupiah(currentBalance)
                                    : "Rp •••••••",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                onPressed: _toggleSaldo,
                                icon: Icon(
                                  _isSaldoVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.white.withOpacity(0.6),
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),

                          // NEW: Monthly Summary
                          Row(
                            children: [
                              // Income
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.arrow_downward,
                                          color: Colors.greenAccent,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Pemasukan",
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(
                                                0.8,
                                              ),
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _formatRupiah(
                                              _calculateMonthlyIncome(
                                                transactions,
                                              ),
                                            ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Expense
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.arrow_upward,
                                          color: Colors.redAccent,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Pengeluaran",
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(
                                                0.8,
                                              ),
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _formatRupiah(
                                              _calculateMonthlyExpense(
                                                transactions,
                                              ),
                                            ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. White Body Container with Menu and List
                  SliverToBoxAdapter(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          // Search Bar
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: "Cari transaksi...",
                                prefixIcon: const Icon(Icons.search),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 16,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  _searchQuery = value;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          // NEW: Filter Chips (Horizontal Scroll)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Row(
                              children: [
                                _buildFilterChip('Semua'),
                                const SizedBox(width: 8),
                                _buildFilterChip('Masuk'),
                                const SizedBox(width: 8),
                                _buildFilterChip('Keluar'),
                                const SizedBox(width: 8),
                                // Optional: You could add more filters here later
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // APP FEATURES (Menu Grid)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: const Text(
                              "APP FEATURES",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Grid Menu
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                return Wrap(
                                  alignment: WrapAlignment.start,
                                  runSpacing: 24,
                                  spacing:
                                      (constraints.maxWidth - (4 * 70)) /
                                      3, // Keep 4 columns spacing
                                  children: [
                                    _buildMenuItem(
                                      Icons.wallet,
                                      "Dompet",
                                      const Color(0xFFF3E5F5),
                                      const Color(0xFF4A148C),
                                      () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const WalletPage(),
                                          ),
                                        );
                                      },
                                    ),
                                    _buildMenuItem(
                                      Icons.flag,
                                      "Impian",
                                      const Color(0xFFFFF3E0),
                                      const Color(0xFFE65100),
                                      () => _onMenuAction('Impian', state),
                                    ),
                                    _buildMenuItem(
                                      Icons.bar_chart,
                                      "Statistik",
                                      const Color(0xFFE3F2FD),
                                      const Color(0xFF0D47A1),
                                      () => _onMenuAction('Statistik', state),
                                    ),
                                    _buildMenuItem(
                                      Icons.table_chart,
                                      "Tabel Transaksi",
                                      const Color(0xFFECEFF1),
                                      Colors.black87,
                                      () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const TransactionTablePage(),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 30),

                          /// LAST TRANSACTIONS Header
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "LAST TRANSACTION",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _currentFilter = 'Semua';
                                    });
                                  },
                                  child: const Text(
                                    "See All",
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),

                  // 3. Sliver List
                  if (_showChart)
                    if (state is TransactionLoaded)
                      SliverToBoxAdapter(
                        child: StatisticsSection(
                          transactions: state.transactions
                              .where(
                                (t) =>
                                    _selectedWalletId == null ||
                                    t.walletId == _selectedWalletId,
                              )
                              .toList(),
                        ),
                      )
                    else
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      )
                  else if (displayList.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Container(
                        color: AppColors.background,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long,
                                size: 60,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "Tidak ada transaksi",
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = displayList[index];
                        return GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) =>
                                  AddTransactionDialog(transaction: item),
                            );
                          },
                          onLongPress: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Hapus Transaksi"),
                                content: const Text(
                                  "Apakah anda yakin ingin menghapus transaksi ini?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Batal"),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      if (item.id != null) {
                                        context.read<TransactionBloc>().add(
                                          DeleteTransactionEvent(item.id!),
                                        );
                                      }
                                      Navigator.pop(context);
                                    },
                                    child: const Text(
                                      "Hapus",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Container(
                            color: AppColors.background,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 6,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  // Icon Box
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: CategoryHelper.getColor(
                                        item.category,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Icon(
                                      CategoryHelper.getIcon(item.category),
                                      color: CategoryHelper.getColor(
                                        item.category,
                                      ),
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  // Details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Colors.black87,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _formatDate(item.createdAt),
                                          style: TextStyle(
                                            color: Colors.grey[500],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Amount
                                  Text(
                                    "${item.isExpense ? '- ' : '+ '}${_formatRupiah(item.amount)}",
                                    style: TextStyle(
                                      color: item.isExpense
                                          ? Colors.redAccent
                                          : Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }, childCount: displayList.length),
                    ),

                  // Bottom padding
                  SliverToBoxAdapter(
                    child: Container(
                      height: 100,
                      color: const Color(0xFFF1F3F6),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        backgroundColor: const Color(0xFF4361EE),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // Helper Widgets

  Widget _buildMenuItem(
    IconData icon,
    String label,
    Color bgColor,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 70, // Fixed width for alignment
            height: 70,
            decoration: BoxDecoration(
              color: itemIsSelected(label)
                  ? const Color(0xFF4361EE)
                  : Colors.white, // Highlight if selected
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: itemIsSelected(label) ? Colors.white : iconColor,
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: itemIsSelected(label)
                  ? const Color(0xFF4361EE)
                  : Colors.grey[600],
              fontSize: 12,
              fontWeight: itemIsSelected(label)
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  bool itemIsSelected(String label) {
    if (label == 'Semua' && _currentFilter == 'Semua' && !_showChart) {
      return true;
    }
    if (label == 'Masuk' && _currentFilter == 'Masuk' && !_showChart) {
      return true;
    }
    if (label == 'Keluar' && _currentFilter == 'Keluar' && !_showChart) {
      return true;
    }
    if (label == 'Statistik' && _showChart) return true;
    return false;
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _currentFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade800,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
