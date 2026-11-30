import 'package:flutter/material.dart';

import 'screens/product_screen.dart';

/// Abas da barra inferior.
enum AppTab { home, catalog, cart, profile }

/// Controla a aba ativa (acessível de qualquer tela, inclusive do detalhe).
class ShellNav {
  ShellNav._();

  static final current = ValueNotifier<AppTab>(AppTab.home);
  static AppTab _previous = AppTab.home;

  static AppTab get previous => _previous;

  static void go(AppTab tab) {
    if (current.value == tab) return;
    _previous = current.value;
    current.value = tab;
  }
}

/// Abre o detalhe de um produto com transição lateral.
Future<void> openProduct(BuildContext context, String productId) {
  return Navigator.of(context).push(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => ProductScreen(productId: productId),
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: const Offset(0.08, 0), end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}
