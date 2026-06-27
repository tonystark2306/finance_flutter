// Port of components/app-shell.tsx — responsive sidebar (wide) / bottom nav.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';
import '../screens/dashboard.dart';
import '../screens/transactions.dart';
import '../screens/statistics.dart';
import '../screens/goals.dart';
import '../screens/budgets.dart';
import '../screens/settings.dart';

class _NavItem {
  final String label;
  final IconData icon;
  const _NavItem(this.label, this.icon);
}

const _nav = [
  _NavItem('Home', Icons.dashboard_outlined),
  _NavItem('Transactions', Icons.swap_horiz),
  _NavItem('Stats', Icons.pie_chart_outline),
  _NavItem('Goals', Icons.flag_outlined),
  _NavItem('Budgets', Icons.account_balance_wallet_outlined),
  _NavItem('Settings', Icons.settings_outlined),
];

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  void _go(BuildContext context, int i) {
    HapticFeedback.selectionClick();
    context.read<AppState>().goToTab(i);
  }

  final _screens = const [
    DashboardScreen(),
    TransactionsScreen(),
    StatisticsScreen(),
    GoalsScreen(),
    BudgetsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final wide = MediaQuery.sizeOf(context).width >= 768;
    final index = context.watch<AppState>().tab;

    final body = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 768),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
          child: IndexedStack(index: index, children: _screens),
        ),
      ),
    );

    if (wide) {
      return Scaffold(
        backgroundColor: p.background,
        body: Row(
          children: [
            Container(
              width: 240,
              decoration: BoxDecoration(
                color: p.card,
                border: Border(right: BorderSide(color: p.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 20, 24, 20),
                    child: Text('💰 Finance',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  for (var i = 0; i < _nav.length; i++)
                    _SidebarItem(
                      item: _nav[i],
                      active: index == i,
                      onTap: () => _go(context, i),
                    ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(bottom: false, child: body),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: p.card,
          border: Border(top: BorderSide(color: p.border)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (var i = 0; i < _nav.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => _go(context, i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_nav[i].icon,
                              size: 20,
                              color: index == i
                                  ? p.primary
                                  : p.mutedForeground),
                          const SizedBox(height: 2),
                          Text(_nav[i].label,
                              style: TextStyle(
                                  fontSize: 10,
                                  color: index == i
                                      ? p.primary
                                      : p.mutedForeground)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final _NavItem item;
  final bool active;
  final VoidCallback onTap;
  const _SidebarItem(
      {required this.item, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: active ? p.muted : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(item.icon,
                    size: 16,
                    color: active ? p.foreground : p.mutedForeground),
                const SizedBox(width: 12),
                Text(item.label,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: active ? p.foreground : p.mutedForeground)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
