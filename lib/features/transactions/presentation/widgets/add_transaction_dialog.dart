import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/transaction.dart' as txn_entity;
import '../../domain/entities/wallet.dart';
import '../blocs/transaction_bloc.dart';
import '../blocs/wallet_bloc.dart';
import 'category_helper.dart';

class AddTransactionDialog extends StatefulWidget {
  final txn_entity.Transaction? transaction;

  const AddTransactionDialog({super.key, this.transaction});

  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final _formKey = GlobalKey<FormState>();

  // Form Fields
  bool _isExpense = true;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  String? _selectedCategory;
  Wallet? _selectedWallet;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Fetch wallets when dialog opens to populate dropdown
    context.read<WalletBloc>().add(GetWalletsEvent());

    // NOTE: Wallet selection for Edit Mode is tricky because we need the Wallet object.
    // For now, we rely on the user re-selecting if needed or match by ID if we had the list.
    // Ideally, we wait for WalletLoaded to set _selectedWallet.

    if (widget.transaction != null) {
      _isExpense = widget.transaction!.isExpense;
      _amountController.text = widget.transaction!.amount.toString();
      _titleController.text = widget.transaction!.title;
      _selectedCategory = widget.transaction!.category;
      _selectedDate = widget.transaction!.createdAt ?? DateTime.now();
      // selectedWallet can't be set easily here without the list of wallets
      // We'll handle this in the BlocBuilder or logic below
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _submitData() {
    if (_formKey.currentState!.validate()) {
      if (_selectedWallet == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Pilih dompet terlebih dahulu")),
        );
        return;
      }
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Pilih kategori terlebih dahulu")),
        );
        return;
      }

      int? amount = int.tryParse(_amountController.text.replaceAll('.', ''));
      if (amount == null || amount <= 0) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Jumlah tidak valid")));
        return;
      }

      final transaction = txn_entity.Transaction(
        id: widget.transaction?.id, // Keep ID if editing
        title: _titleController.text,
        amount: amount,
        isExpense: _isExpense,
        category: _selectedCategory!,
        walletId: _selectedWallet!.id,
        createdAt: _selectedDate,
      );

      if (widget.transaction == null) {
        // Add Transaction
        context.read<TransactionBloc>().add(AddTransactionEvent(transaction));
      } else {
        // Update Transaction
        context.read<TransactionBloc>().add(
          UpdateTransactionEvent(transaction),
        );
      }

      // Close dialog
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.transaction == null ? "Tambah Transaksi" : "Edit Transaksi",
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Type Toggle
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isExpense = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isExpense
                              ? Colors.red.withOpacity(0.1)
                              : Colors.grey[100],
                          border: Border.all(
                            color: _isExpense ? Colors.red : Colors.transparent,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Text(
                            "Pengeluaran",
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isExpense = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isExpense
                              ? Colors.green.withOpacity(0.1)
                              : Colors.grey[100],
                          border: Border.all(
                            color: !_isExpense
                                ? Colors.green
                                : Colors.transparent,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Text(
                            "Pemasukan",
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 2. Amount Field
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Jumlah (Rp)",
                  prefixText: "Rp ",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 16),

              // 3. Wallet Dropdown
              BlocBuilder<WalletBloc, WalletState>(
                builder: (context, state) {
                  if (state is WalletLoading) {
                    return const LinearProgressIndicator();
                  }

                  List<Wallet> wallets = [];
                  if (state is WalletLoaded) {
                    wallets = state.wallets;
                    // If editing and wallet not set yet, try to find it
                    if (widget.transaction != null && _selectedWallet == null) {
                      try {
                        _selectedWallet = wallets.firstWhere(
                          (w) => w.id == widget.transaction!.walletId,
                        );
                      } catch (_) {}
                    }
                  }

                  return DropdownButtonFormField<Wallet>(
                    initialValue: _selectedWallet,
                    decoration: InputDecoration(
                      labelText: "Pilih Dompet",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: wallets.map((w) {
                      return DropdownMenuItem(value: w, child: Text(w.name));
                    }).toList(),
                    onChanged: (val) {
                      setState(() => _selectedWallet = val);
                    },
                    validator: (val) => val == null ? "Pilih dompet" : null,
                  );
                },
              ),
              const SizedBox(height: 16),

              // 4. Category Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: "Kategori",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items:
                    (_isExpense
                            ? CategoryHelper.expenseCategories
                            : CategoryHelper.incomeCategories)
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Row(
                              children: [
                                Icon(
                                  CategoryHelper.getIcon(c),
                                  size: 18,
                                  color: CategoryHelper.getColor(c),
                                ),
                                const SizedBox(width: 8),
                                Text(c),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                onChanged: (val) {
                  setState(() => _selectedCategory = val);
                },
                validator: (val) => val == null ? "Pilih kategori" : null,
              ),
              const SizedBox(height: 16),

              // 5. Title Field
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: "Catatan / Judul",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 16),

              // 6. Date Picker
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: "Tanggal",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(DateFormat('d MMMM yyyy').format(_selectedDate)),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Batal", style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: _submitData,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4361EE),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(widget.transaction == null ? "Simpan" : "Update"),
        ),
      ],
    );
  }
}
