import 'package:flutter/material.dart';
import 'core/theme/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'injection_container.dart' as di;

import 'features/transactions/presentation/pages/splash_page.dart'; // Import Splash
import 'features/transactions/presentation/blocs/transaction_bloc.dart';
import 'features/transactions/presentation/blocs/wallet_bloc.dart'; // Import

import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  await Supabase.initialize(
    url: 'https://edmgmkmnbyjbcikmafqi.supabase.co',
    anonKey: 'sb_publishable_cf_UIwp8ZEE797au6_miJw_qV-Tqyrs',
  );

  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Cek apakah ada session user yang aktif
    // final session = Supabase.instance.client.auth.currentSession;
    // final bool isLoggedIn = session != null;

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<TransactionBloc>()),
        BlocProvider(
          create: (_) => di.sl<WalletBloc>()..add(GetWalletsEvent()),
        ), // Load instantly
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'DompetGw',
        theme: ThemeData(
          primaryColor: AppColors.primary,
          colorScheme: ColorScheme.fromSwatch().copyWith(
            primary: AppColors.primary,
            secondary: AppColors.accent,
          ),
          scaffoldBackgroundColor: AppColors.background,
          useMaterial3: true,
        ),
        // Entry Point -> Splash Screen
        home: const SplashPage(),
      ),
    );
  }
}
