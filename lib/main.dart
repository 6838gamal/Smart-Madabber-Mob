import 'dart:async';
import 'dart:io';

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
import 'providers/app_provider.dart'; // مؤقتاً لـ storage فقط
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

// ============================================================
// سجل التشخيص — يُكتب في %LOCALAPPDATA%\SmartMudabber\startup.log
// ============================================================
File? _logFile;

void _initLog() {
  try {
    final localAppData = Platform.environment['LOCALAPPDATA'];
    if (localAppData == null || localAppData.isEmpty) return;
    final dir = Directory('$localAppData\\SmartMudabber');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    _logFile = File('${dir.path}\\startup.log');
    _logFile!.writeAsStringSync(
      '=== Smart Mudabber Startup Log ===\n'
      'TIME: ${DateTime.now().toIso8601String()}\n'
      'EXE: ${Platform.resolvedExecutable}\n'
      'OS: ${Platform.operatingSystem} ${Platform.operatingSystemVersion}\n'
      'DART: ${Platform.version}\n'
      '=====================================\n\n',
      mode: FileMode.append,
    );
  } catch (_) {
    // لا شيء
  }
}

void _log(String label, [Object? error, StackTrace? stack]) {
  try {
    final ts = DateTime.now().toIso8601String();
    final buf = StringBuffer();
    buf.writeln('[$ts] $label');
    if (error != null) buf.writeln('  ERROR: $error');
    if (stack != null) buf.writeln('  STACK:\n$stack');
    buf.writeln();
    _logFile?.writeAsStringSync(buf.toString(), mode: FileMode.append);
  } catch (_) {
    // لا شيء
  }
}

void main() async {
  // 1) تهيئة Flutter Binding أولاً
  WidgetsFlutterBinding.ensureInitialized();

  // 2) تهيئة السجل
  _initLog();
  _log('main() started');

  // 3) التقاط أخطاء Flutter Framework
  FlutterError.onError = (FlutterErrorDetails details) {
    _log('FLUTTER ERROR', details.exception, details.stack);
    FlutterError.presentError(details);
  };

  // 4) التقاط أخطاء PlatformDispatcher
  WidgetsBinding.instance.platformDispatcher.onError =
      (Object error, StackTrace stack) {
    _log('PLATFORM ERROR', error, stack);
    return true;
  };

  // 5) تشغيل التطبيق داخل Zone محمي
  runZonedGuarded(
    () {
      _log('runZonedGuarded: calling runApp()');
      runApp(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) {
              _log('creating SettingsProvider');
              return SettingsProvider()..init();
            }),
            ChangeNotifierProvider(create: (_) {
              _log('creating NavigationProvider');
              return NavigationProvider();
            }),
            ChangeNotifierProvider(create: (_) {
              _log('creating CoreProvider');
              return CoreProvider();
            }),
            ChangeNotifierProvider(create: (_) {
              _log('creating InventoryProvider');
              return InventoryProvider();
            }),
            ChangeNotifierProvider(create: (_) {
              _log('creating TreasuryProvider');
              return TreasuryProvider();
            }),
            ChangeNotifierProvider(create: (_) {
              _log('creating AppProvider');
              return AppProvider();
            }),
            ChangeNotifierProvider(create: (ctx) {
              _log('creating SalesProvider');
              final app = ctx.read<AppProvider>();
              final sales = SalesProvider(app.storage);
              sales.init();
              return sales;
            }),
            ChangeNotifierProvider(create: (ctx) {
              _log('creating PurchasesProvider');
              final app = ctx.read<AppProvider>();
              final purchases = PurchasesProvider(app.storage);
              purchases.init();
              return purchases;
            }),
          ],
          child: const SmartAdvisorApp(),
        ),
      );
      _log('runApp() returned');
    },
    (Object error, StackTrace stack) {
      _log('ZONE ERROR', error, stack);
    },
  );
}

class SmartAdvisorApp extends StatelessWidget {
  const SmartAdvisorApp({super.key});

  @override
  Widget build(BuildContext context) {
    _log('SmartAdvisorApp.build()');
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
