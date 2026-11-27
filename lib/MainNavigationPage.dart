import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'history_page.dart';
import 'pages/plant_identification_page.dart';
import 'pages/settings_page.dart';
import 'pages/discoveries_page.dart';
import 'theme/app_theme.dart';

class MainNavigationPage extends StatefulWidget {
  @override
  _MainNavigationPageState createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _index = 0;

  static final List<Widget> _pages = [
    PlantIdentificationPage(),
    HistoryPage(),
    const DiscoveriesPage(),
    const SettingsPage(),
  ];

  static const _items = [
    _NavItem(icon: Icons.home_rounded,    label: 'Accueil'),
    _NavItem(icon: Icons.history_rounded, label: 'Historique'),
    _NavItem(icon: Icons.explore_outlined,label: 'Découvertes'),
    _NavItem(icon: Icons.settings_outlined,label: 'Paramètres'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(index: _index, children: _pages),
            ),
            _BottomNav(
              selectedIndex: _index,
              items: _items,
              onTap: (i) => setState(() => _index = i),
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Nav pilule flottante
// ─────────────────────────────────────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final List<_NavItem> items;
  final void Function(int) onTap;
  final bool isDark;

  const _BottomNav({
    required this.selectedIndex,
    required this.items,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      height: 76,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : AppColors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.35 : 0.06),
            blurRadius: 25,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(items.length, (i) {
          final selected = i == selectedIndex;
          return GestureDetector(
            onTap: () => onTap(i),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 60,
              height: 62,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: selected ? 52 : 38,
                    height: selected ? 28 : 34,
                    decoration: BoxDecoration(
                      color: selected
                          ? (isDark ? const Color(0xFF1C3325) : const Color(0xFFF0F8ED))
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(selected ? 18 : 12),
                    ),
                    child: Icon(
                      items[i].icon,
                      size: 20,
                      color: selected
                          ? AppColors.greenDark
                          : (isDark ? const Color(0xFF888888) : const Color(0xFF777777)),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    child: selected
                        ? Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              items[i].label,
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: AppColors.greenDark,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
