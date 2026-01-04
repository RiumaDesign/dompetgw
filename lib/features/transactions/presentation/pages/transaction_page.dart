
            import 'package:flutter/material.dart';

            class transactionsPage extends StatelessWidget {
                const transactionsPage({super.key});

                static const String routeName = '/transactions';

                @override
                Widget build(BuildContext context) {
                    return Scaffold(
                        appBar: AppBar(
                            title: const Text('transactions'),
                        ),
                        body: const Center(
                            child: Text('transactions Page'),
                        ),
                    );
                }
            }