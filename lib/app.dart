import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:renqing_app/constants/app_theme.dart';
import 'package:renqing_app/screens/home_screen.dart';
import 'package:renqing_app/screens/statistics_screen.dart';
import 'package:renqing_app/screens/settings_screen.dart';

class RenqingApp extends StatelessWidget {
  const RenqingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '礼尚往来',
      theme: AppTheme.light,
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const MainShell(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final _pageController = PageController();

  static const _pages = [
    HomeScreen(),
    StatisticsScreen(),
    SettingsScreen(),
  ];

  static const _tabs = [
    ('记录', Icons.receipt_long_outlined, Icons.receipt_long),
    ('统计', Icons.bar_chart_outlined, Icons.bar_chart),
    ('设置', Icons.settings_outlined, Icons.settings),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => _pageController.animateToPage(
          i,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        ),
        items: _tabs
            .map((t) => BottomNavigationBarItem(
                  icon: Icon(t.$2),
                  activeIcon: Icon(t.$3),
                  label: t.$1,
                ))
            .toList(),
      ),
    );
  }
}
