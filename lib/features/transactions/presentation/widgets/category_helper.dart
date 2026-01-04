import 'package:flutter/material.dart';

class CategoryHelper {
  // Categories
  static const String makanan = 'Makanan';
  static const String transport = 'Transport';
  static const String belanja = 'Belanja';
  static const String topUp = 'Top Up';
  static const String tagihan = 'Tagihan';
  static const String hiburan = 'Hiburan';
  static const String kesehatan = 'Kesehatan';
  static const String pendidikan = 'Pendidikan';
  static const String gaji = 'Gaji';
  static const String hadiah = 'Hadiah';
  static const String investasi = 'Investasi';
  static const String lainnya = 'Lainnya';

  static const List<String> expenseCategories = [
    makanan,
    transport,
    belanja,
    topUp,
    tagihan,
    hiburan,
    kesehatan,
    pendidikan,
    lainnya,
  ];

  static const List<String> incomeCategories = [
    gaji,
    hadiah,
    investasi,
    lainnya,
  ];

  static IconData getIcon(String category) {
    switch (category) {
      case makanan:
        return Icons.fastfood;
      case transport:
        return Icons.directions_car;
      case belanja:
        return Icons.shopping_bag;
      case topUp:
        return Icons.account_balance_wallet;
      case tagihan:
        return Icons.receipt;
      case hiburan:
        return Icons.movie;
      case kesehatan:
        return Icons.local_hospital;
      case pendidikan:
        return Icons.school;
      case gaji:
        return Icons.monetization_on;
      case hadiah:
        return Icons.card_giftcard;
      case investasi:
        return Icons.trending_up;
      case lainnya:
      default:
        return Icons.category; // Or Icons.help_outline
    }
  }

  static Color getColor(String category) {
    switch (category) {
      case makanan:
        return Colors.orange;
      case transport:
        return Colors.blue;
      case belanja:
        return Colors.purple;
      case topUp:
        return Colors.cyan;
      case tagihan:
        return Colors.red;
      case hiburan:
        return Colors.pink;
      case kesehatan:
        return Colors.green;
      case pendidikan:
        return Colors.indigo;
      case gaji:
        return Colors.green;
      case hadiah:
        return Colors.amber;
      case investasi:
        return Colors.teal;
      case lainnya:
      default:
        return Colors.grey;
    }
  }
}
