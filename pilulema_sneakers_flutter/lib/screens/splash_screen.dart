import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

/// Tela de abertura (Figma: iphone-17-pro-max-splash).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _enter(BuildContext context) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => const HomeShell(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fundo: foto do Figma (se existir) ou degradê roxo.
          AppImage(
            Catalog.splashBackground,
            fallback: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, 0.1),
                  radius: 1.1,
                  colors: [Color(0xFF3A2A48), Color(0xFF15111A), AppColors.bg],
                  stops: [0, 0.55, 1],
                ),
              ),
            ),
          ),
          const ColoredBox(color: Color(0xA6000000)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.gutter),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  const _Brand(),
                  const Spacer(flex: 4),
                  PrimaryButton(
                    label: 'ENTRAR NA LOJA',
                    icon: Icons.arrow_forward,
                    height: 57.3,
                    radius: AppRadius.lg,
                    fontSize: 16.4,
                    onPressed: () => _enter(context),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  Text(
                    'Ao entrar, você concorda com nossos termos de uso.',
                    textAlign: TextAlign.center,
                    style: AppText.body(size: 12.3, color: AppColors.muted),
                  ),
                  const SizedBox(height: AppSpace.md),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.3, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            border: Border.all(color: AppColors.primary),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(
            'CURADORIA JORDAN',
            style: AppText.body(size: 12.3, weight: FontWeight.w700, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Text('PILULEMA', style: AppText.display(size: 40.9, weight: FontWeight.w900, color: AppColors.primary, height: 1.1)),
        Text('SNEAKERS', style: AppText.display(size: 28.7, weight: FontWeight.w300, height: 1.1)),
        const SizedBox(height: AppSpace.lg),
        Text(
          'Lançamentos raros da linha Jordan. Curadoria premium. Herança streetwear entregue direto para sua coleção.',
          textAlign: TextAlign.center,
          style: AppText.body(size: 15.3, color: AppColors.muted, height: 1.5),
        ),
      ],
    );
  }
}
