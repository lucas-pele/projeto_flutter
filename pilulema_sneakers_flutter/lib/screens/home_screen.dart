import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

/// Início / descoberta (Figma: iphone-17-pro-max-home).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trending = Catalog.products.where((p) => p.trending != null).toList()
      ..sort((a, b) => a.trending!.compareTo(b.trending!));
    final others = Catalog.products.where((p) => p.trending == null && !p.featured);
    final carousel = [...trending, ...others];

    return ListView(
      padding: const EdgeInsets.only(top: AppSpace.gutter, bottom: AppSpace.gutter),
      children: [
        const _Header(),
        const SizedBox(height: AppSpace.gutter),
        const _FeaturedCard(),
        const SizedBox(height: AppSpace.gutter),

        // Marcas
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Marcas', style: AppText.display(size: 18.4)),
              const SizedBox(height: AppSpace.md),
              PillChip(label: 'Jordan', active: true, large: true, onTap: () => ShellNav.go(AppTab.catalog)),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.gutter),

        // Em Alta
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.gutter),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Em Alta', style: AppText.display(size: 18.4)),
              GestureDetector(
                onTap: () => ShellNav.go(AppTab.catalog),
                child: Text(
                  'Ver Tudo',
                  style: AppText.body(size: 14.3, weight: FontWeight.w600, color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        SizedBox(
          height: 232,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.gutter),
            physics: const BouncingScrollPhysics(),
            itemCount: carousel.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpace.sm),
            itemBuilder: (_, i) => ProductCard(product: carousel[i], width: 184),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.gutter),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => ShellNav.go(AppTab.profile),
              child: Row(
                children: [
                  const Avatar(size: 41),
                  const SizedBox(width: AppSpace.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bem-vindo de volta,', style: AppText.body(size: 12.3, color: AppColors.muted)),
                      const SizedBox(height: 2),
                      Text(Catalog.userName, style: AppText.display(size: 16.4)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          IconSurfaceButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notificações',
            onTap: () => showToast(context, 'Nenhuma notificação nova'),
          ),
        ],
      ),
    );
  }
}

/// Card grande "Lançamento da semana".
class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard();

  @override
  Widget build(BuildContext context) {
    final p = Catalog.featuredProduct;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.gutter),
      child: Pressable(
        onTap: () => openProduct(context, p.id),
        scale: 0.985,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: SizedBox(
            height: 194.4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppImage(
                  Catalog.featuredBackground,
                  fallback: Container(
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0.4, -0.2),
                        radius: 1.2,
                        colors: [Color(0xFF4A4A52), Color(0xFF26262C), AppColors.surface],
                      ),
                    ),
                  ),
                ),
                const ColoredBox(color: Color(0x66000000)),
                Padding(
                  padding: const EdgeInsets.all(AppSpace.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'LANÇAMENTO DA SEMANA',
                          style: AppText.body(size: 10.2, weight: FontWeight.w800, color: AppColors.onPrimary),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("AJ4 'BRED REIMAGINED'", style: AppText.display(size: 22.5, weight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(
                            'EXCLUSIVO · ${brl(p.price)}',
                            style: AppText.body(size: 13.3, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Foto do usuário com borda roxa.
class Avatar extends StatelessWidget {
  const Avatar({super.key, this.size = 41});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: ClipOval(child: AppImage(Catalog.avatar, width: size, height: size)),
    );
  }
}
