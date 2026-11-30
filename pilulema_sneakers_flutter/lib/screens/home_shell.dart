import 'package:flutter/material.dart';

import '../navigation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// Estrutura principal com as 4 abas e a barra inferior.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _pages = [HomeScreen(), CatalogScreen(), CartScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppTab>(
      valueListenable: ShellNav.current,
      builder: (context, tab, _) {
        return PopScope(
          // Botão "voltar" do Android: primeiro volta para a aba Início.
          canPop: tab == AppTab.home,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) ShellNav.go(AppTab.home);
          },
          child: Scaffold(
            body: SafeArea(
              bottom: false,
              child: IndexedStack(index: tab.index, children: _pages),
            ),
            bottomNavigationBar: _BottomBar(current: tab),
          ),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.current});

  final AppTab current;

  @override
  Widget build(BuildContext context) {
    final count = AppScope.of(context).cartCount;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 73.7,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.gutter),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _TabItem(tab: AppTab.home, label: 'Início', icon: Icons.explore_outlined, current: current),
                _TabItem(tab: AppTab.catalog, label: 'Catálogo', icon: Icons.search, current: current),
                _TabItem(
                  tab: AppTab.cart,
                  label: 'Carrinho',
                  icon: Icons.shopping_bag_outlined,
                  current: current,
                  badge: count,
                ),
                _TabItem(tab: AppTab.profile, label: 'Perfil', icon: Icons.person_outline, current: current),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.label,
    required this.icon,
    required this.current,
    this.badge = 0,
  });

  final AppTab tab;
  final String label;
  final IconData icon;
  final AppTab current;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final active = tab == current;
    final color = active ? AppColors.primary : AppColors.muted;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => ShellNav.go(tab),
        child: SizedBox(
          width: 65.5,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, size: 24.5, color: color),
                  if (badge > 0)
                    Positioned(
                      top: -4,
                      right: -6,
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(badge),
                        tween: Tween(begin: 1.4, end: 1),
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutBack,
                        builder: (_, s, child) => Transform.scale(scale: s, child: child),
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 16.4),
                          height: 16.4,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8.2),
                          ),
                          child: Text(
                            '$badge',
                            style: AppText.body(size: 10.2, weight: FontWeight.w800, color: AppColors.onPrimary),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppText.body(
                  size: 10.2,
                  weight: active ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
