import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../ui/apple_chrome.dart';
import '../ui/apple_toast.dart';
import 'home_screen.dart';
import 'info_screen.dart';
import 'news_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  final VoidCallback onLogout;
  final UserModel? user;

  const MainShell({super.key, required this.onLogout, this.user});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  late final PageController _pageController;

  static const List<AppleGlassNavItem> _navItems = [
    AppleGlassNavItem(
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view_rounded,
      label: 'Beranda',
    ),
    AppleGlassNavItem(
      icon: Icons.info_outline_rounded,
      selectedIcon: Icons.info_rounded,
      label: 'Info',
    ),
    AppleGlassNavItem(
      icon: Icons.newspaper_outlined,
      selectedIcon: Icons.newspaper_rounded,
      label: 'Berita',
    ),
    AppleGlassNavItem(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'Profil',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 340),
      curve: AppMotion.easeOut,
    );
  }

  void _showComingSoon(String title) {
    AppleToast.show(
      context,
      title: '$title segera hadir',
      description: 'Modul ini sedang dalam tahap pengembangan.',
      tone: AppleToastTone.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(
        user: widget.user,
        onOpenMenu: _showComingSoon,
        onOpenProfileTab: () => _onTabTapped(3),
      ),
      InfoScreen(user: widget.user),
      const NewsScreen(),
      ProfileScreen(user: widget.user, onLogout: widget.onLogout),
    ];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        physics: const ClampingScrollPhysics(),
        children: screens,
      ),
      bottomNavigationBar: AppleGlassDock(
        selectedIndex: _currentIndex,
        onSelected: _onTabTapped,
        items: _navItems,
        pageController: _pageController,
      ),
    );
  }
}
