import 'package:flutter/material.dart';
import 'package:renqing_app/constants/app_theme.dart';
import 'package:renqing_app/screens/home_screen.dart';
import 'package:renqing_app/screens/statistics_screen.dart';
import 'package:renqing_app/screens/settings_screen.dart';

class RenqingApp extends StatelessWidget {
  const RenqingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '人情往来',
      theme: AppTheme.light,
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

class _MainShellState extends State<MainShell> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late final AnimationController _animController;

  final _screens = const [
    HomeScreen(),
    StatisticsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _animController.value = 1.0;
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onTabChange(int index) {
    if (index == _currentIndex) return;
    _animController.reverse().then((_) {
      setState(() => _currentIndex = index);
      _animController.forward();
    });
  }

  static const _tabs = [
    ('记录', Icons.receipt_long_outlined, Icons.receipt_long),
    ('统计', Icons.bar_chart_outlined, Icons.bar_chart),
    ('设置', Icons.settings_outlined, Icons.settings),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _animController,
        child: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabChange,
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
