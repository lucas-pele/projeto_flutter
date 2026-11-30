import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../navigation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Detalhe do produto (Figma: iphone-17-pro-max-detail).
class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  late final Product? _product = Catalog.byId(widget.productId);
  int? _size;

  @override
  void initState() {
    super.initState();
    final p = _product;
    if (p != null) {
      final available = Catalog.sizes.where(p.isAvailable).toList();
      _size = available.contains(41) ? 41 : (available.isEmpty ? null : available.first);
    }
  }

  void _add(Product p) {
    final size = _size;
    if (size == null) return;
    AppScope.read(context).addToCart(p.id, size);
    final navigator = Navigator.of(context);
    showToast(
      context,
      'Adicionado à sacola · BR $size',
      actionLabel: 'VER SACOLA',
      onAction: () {
        navigator.popUntil((route) => route.isFirst);
        ShellNav.go(AppTab.cart);
      },
    );
  }

  void _toggleFav(Product p) {
    final added = AppScope.read(context).toggleFavorite(p.id);
    showToast(context, added ? 'Adicionado aos favoritos' : 'Removido dos favoritos');
  }

  @override
  Widget build(BuildContext context) {
    final p = _product;
    if (p == null) {
      return Scaffold(
        body: Center(
          child: EmptyState(
            icon: Icons.search_off,
            message: 'Produto não encontrado.',
            action: PillChip(label: 'Voltar', active: true, onTap: () => Navigator.pop(context)),
          ),
        ),
      );
    }

    final fav = AppScope.of(context).isFavorite(p.id);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpace.gutter, AppSpace.gutter, AppSpace.gutter, AppSpace.gutter),
                children: [
                  // Voltar / favoritar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconSurfaceButton(
                        icon: Icons.arrow_back,
                        tooltip: 'Voltar',
                        size: 41,
                        iconSize: 18.4,
                        round: true,
                        bordered: true,
                        onTap: () => Navigator.pop(context),
                      ),
                      IconSurfaceButton(
                        icon: fav ? Icons.favorite : Icons.favorite_border,
                        tooltip: 'Favoritar',
                        size: 41,
                        iconSize: 18.4,
                        round: true,
                        bordered: true,
                        iconColor: AppColors.primary,
                        onTap: () => _toggleFav(p),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),

                  // Foto em "estúdio"
                  Container(
                    height: 266,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.xxl - 1),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AppImage(p.hero ?? p.image),
                          // sombra interna do Figma
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x59000000), Color(0x00000000), Color(0x00000000), Color(0x33000000)],
                                stops: [0, 0.18, 0.85, 1],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),

                  // Título e descrição
                  Text(p.title, style: AppText.display(size: 24.5, weight: FontWeight.w800, height: 1.2)),
                  const SizedBox(height: 4),
                  Text(p.colors, style: AppText.body(size: 14.3, color: AppColors.muted)),
                  const SizedBox(height: AppSpace.md),
                  Text(p.description, style: AppText.body(size: 13.3, color: AppColors.muted, height: 1.5)),
                  const SizedBox(height: AppSpace.xl),

                  // Tamanhos
                  Text('Selecione o Tamanho (BR)', style: AppText.display(size: 14.3)),
                  const SizedBox(height: AppSpace.md),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in Catalog.sizes)
                        _SizeButton(
                          size: s,
                          soldOut: !p.isAvailable(s),
                          selected: _size == s,
                          onTap: () => setState(() => _size = s),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            _CheckoutBar(
              price: p.price,
              enabled: _size != null,
              onAdd: () => _add(p),
            ),
          ],
        ),
      ),
    );
  }
}

class _SizeButton extends StatelessWidget {
  const _SizeButton({
    required this.size,
    required this.soldOut,
    required this.selected,
    required this.onTap,
  });

  final int size;
  final bool soldOut;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: !soldOut,
      label: soldOut ? 'Tamanho $size esgotado' : 'Tamanho $size',
      child: Pressable(
        onTap: soldOut ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: soldOut ? null : 81.9,
          height: 37.9,
          padding: EdgeInsets.symmetric(horizontal: soldOut ? 6 : 0),
          alignment: soldOut ? null : Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(10.2),
            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
          ),
          child: soldOut
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('$size', style: AppText.body(size: 13.3, weight: FontWeight.w500, color: AppColors.muted, height: 1)),
                    const SizedBox(height: 2),
                    Text('ESGOTADO', style: AppText.body(size: 9.2, weight: FontWeight.w700, color: AppColors.muted2, height: 1)),
                  ],
                )
              : Text(
                  '$size',
                  style: AppText.body(size: 13.3, weight: selected ? FontWeight.w700 : FontWeight.w500),
                ),
        ),
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.price, required this.enabled, required this.onAdd});

  final double price;
  final bool enabled;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      padding: const EdgeInsets.fromLTRB(AppSpace.gutter, AppSpace.md, AppSpace.gutter, 0),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpace.md),
        child: Container(
          padding: const EdgeInsets.only(top: AppSpace.lg),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PREÇO TOTAL', style: AppText.body(size: 12.3, color: AppColors.muted)),
                  const SizedBox(height: 2),
                  Text(brl(price), style: AppText.display(size: 24.5, weight: FontWeight.w900, color: AppColors.primary)),
                ],
              ),
              const SizedBox(width: AppSpace.xl),
              Expanded(
                child: PrimaryButton(
                  label: enabled ? 'ADICIONAR AO CARRINHO' : 'ESGOTADO',
                  leadingIcon: Icons.shopping_bag_outlined,
                  fontSize: 12.3,
                  onPressed: enabled ? onAdd : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
