import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/budget_controller.dart';
import 'screens/app_shell.dart';
import 'services/budget_storage.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusBudgetApp());
}

class CampusBudgetApp extends StatelessWidget {
  const CampusBudgetApp({super.key, this.storage});

  final BudgetStorage? storage;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          BudgetController(storage ?? SharedPreferencesBudgetStorage())
            ..initialize(),
      child: MaterialApp(
        title: 'Campus Budget',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _AppGate(),
      ),
    );
  }
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BudgetController>();

    if (controller.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (controller.loadError != null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 54,
                      color: AppColors.expense,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Your budget could not be loaded',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      controller.loadError!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      onPressed: controller.initialize,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return const AppShell();
  }
}
