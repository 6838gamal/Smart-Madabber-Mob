import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'providers/settings_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/core_provider.dart';
import 'providers/inventory_provider.dart';
import 'providers/treasury_provider.dart';
import 'providers/sales_provider.dart';
import 'providers/purchases_provider.dart';
import 'providers/app_provider.dart';   // مؤقتاً لـ storage فقط
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        // ── الإعدادات (اللغة/الثيم/التحميل) ──────────────
        ChangeNotifierProvider(create: (_) => SettingsProvider()..init()),

        // ── التنقل ───────────────────────────────────────
        ChangeNotifierProvider(create: (_) => NavigationProvider()),

        // ── البيانات المرجعية ────────────────────────────
        ChangeNotifierProvider(create: (_) => CoreProvider()),

        // ── المخزون ──────────────────────────────────────
        ChangeNotifierProvider(create: (_) => InventoryProvider()),

        // ── الخزينة ──────────────────────────────────────
        ChangeNotifierProvider(create: (_) => TreasuryProvider()),

        // ── AppProvider (مؤقتاً: storage) ────────────────
        ChangeNotifierProvider(create: (_) => AppProvider()),

        // ── المبيعات ─────────────────────────────────────
        ChangeNotifierProvider(create: (ctx) {
          final app = ctx.read<AppProvider>();
          final sales = SalesProvider(app.storage);
          sales.init();
          return sales;
        }),

        // ── المشتريات ────────────────────────────────────
        ChangeNotifierProvider(create: (ctx) {
          final app = ctx.read<AppProvider>();
          final purchases = PurchasesProvider(app.storage);
          purchases.init();
          return purchases;
        }),
      ],
      child: const SmartAdvisorApp(),
    ),
  );
}

class SmartAdvisorApp extends StatelessWidget {
  const SmartAdvisorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isAr = settings.language == 'ar';

    return MaterialApp(
      title: 'المدبّر الذكي — Smart Advisor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(settings.language),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: settings.isLoading ? const _SplashScreen() : const HomeScreen(),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.psychology_rounded,
                  color: Colors.white, size: 38),
            ),
            const SizedBox(height: 20),
            const Text('المدبّر الذكي',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryLight)),
            const SizedBox(height: 4),
            const Text('Smart Advisor',
                style: TextStyle(
                    fontSize: 15, color: AppColors.textSecondaryLight)),
            const SizedBox(height: 32),
            const CircularProgressIndicator(
                color: AppColors.primary, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}
