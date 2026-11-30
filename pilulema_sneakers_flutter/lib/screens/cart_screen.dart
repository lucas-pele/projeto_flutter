import 'package:flutter/material.dart';

import '../data/models.dart';
import '../navigation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Sacola de compras (Figma: iphone-17-pro-max-cart).
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context) async {
    final order = AppScope.read(context).checkout();
    final goToOrders = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: const Icon(Icons.check, size: 32, color: AppColors.onPrimary),
              ),
              const SizedBox(height: 14),
              Text('Pedido confirmado!', style: AppText.display(size: 20, weight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  style: AppText.body(size: 14, color: AppColors.muted, height: 1.5),
                  children: [
                    const TextSpan(text: 'Pedido '),
                    TextSpan(text: '#${order.id}', style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700)),
                    const TextSpan(text: ' no valor de '),
                    TextSpan(text: brl(order.total ?? 0), style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700)),
                    const TextSpan(text: '.\nVocê pode acompanhar no seu perfil.'),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: 'VER MEUS PEDIDOS', onPressed: () => Navigator.pop(context, true)),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Continuar comprando', style: AppText.body(weight: FontWeight.w600, color: AppColors.primary)),
              ),
            ],
          ),
          ),
        ),
      ),
    );
    ShellNav.go(goToOrders == true ? AppTab.profile : AppTab.catalog);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = state.cartItems;
    final count = state.cartCount;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.gutter, AppSpace.gutter, AppSpace.gutter, AppSpace.gutter),
            children: [
              // Voltar / continuar comprando
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _PillButton(
                    icon: Icons.arrow_back,
                    label: 'Voltar',
                    onTap: () {
                      final prev = ShellNav.previous;
                      ShellNav.go(prev == AppTab.cart ? AppTab.home : prev);
                    },
                  ),
                  _PillButton(
                    label: 'Continuar comprando',
                    color: AppColors.primary,
                    onTap: () => ShellNav.go(AppTab.catalog),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xl),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        'Sacola de Compras',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.display(size: 23.5, weight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$count ${count == 1 ? 'item' : 'itens'}',
                      style: AppText.body(size: 14.3, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),

              if (items.isEmpty)
                EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  message: 'Sua sacola está vazia.',
                  action: PillChip(
                    label: 'Ver lançamentos',
                    active: true,
                    large: true,
                    onTap: () => ShellNav.go(AppTab.catalog),
                  ),
                )
              else ...[
                for (final e in items) ...[
                  _CartItemTile(item: e.item, product: e.product),
                  const SizedBox(height: 9),
                ],
                const SizedBox(height: AppSpace.md),
                const _PromoBox(),
                const SizedBox(height: AppSpace.xl),
                const _Summary(),
              ],
            ],
          ),
        ),
        if (items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.gutter, 6, AppSpace.gutter, 6),
            child: PrimaryButton(
              label: 'FINALIZAR PEDIDO',
              icon: Icons.lock_outline,
              onPressed: () => _checkout(context),
            ),
          ),
      ],
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.onTap, this.icon, this.color = AppColors.muted});

  final String label;
  final IconData? icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: SurfaceBox(
        radius: AppRadius.md,
        padding: const EdgeInsets.symmetric(horizontal: 12.3, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16.4, color: color),
              const SizedBox(width: 8),
            ],
            Text(label, style: AppText.body(size: 14.3, weight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item, required this.product});

  final CartItem item;
  final Product product;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    return Dismissible(
      key: ObjectKey(item),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => state.remove(item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.muted),
      ),
      child: SurfaceBox(
        child: Row(
          children: [
            GestureDetector(
              onTap: () => openProduct(context, product.id),
              child: AppImage(product.image, width: 82, height: 74, radius: AppRadius.md),
            ),
            const SizedBox(width: AppSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.short,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.display(size: 14.8),
                            ),
                            const SizedBox(height: 2),
                            Text('BR ${item.size}', style: AppText.body(size: 12.3, color: AppColors.muted)),
                          ],
                        ),
                      ),
                      Pressable(
                        onTap: () => state.remove(item),
                        child: SurfaceBox(
                          color: AppColors.surface2,
                          radius: AppRadius.sm,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.delete_outline, size: 14.3, color: AppColors.muted),
                              const SizedBox(width: 6),
                              Text('Remover', style: AppText.body(size: 12.3, weight: FontWeight.w700, color: AppColors.muted)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _QtyControl(
                        qty: item.qty,
                        onMinus: () => state.setQty(item, item.qty - 1),
                        onPlus: () => state.setQty(item, item.qty + 1),
                      ),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            brl(product.price * item.qty),
                            style: AppText.display(size: 16.4, weight: FontWeight.w800, color: AppColors.primary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyControl extends StatelessWidget {
  const _QtyControl({required this.qty, required this.onMinus, required this.onPlus});

  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    Widget btn(String t, Color c, VoidCallback onTap, String label) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: 26,
              height: 26,
              child: Center(child: Text(t, style: AppText.body(size: 14.3, weight: FontWeight.w700, color: c))),
            ),
          ),
        );

    return Container(
      decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(AppRadius.sm)),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn('-', AppColors.muted, onMinus, 'Diminuir'),
          SizedBox(
            width: 16,
            child: Text('$qty', textAlign: TextAlign.center, style: AppText.body(size: 14.3, weight: FontWeight.w700)),
          ),
          btn('+', AppColors.primary, onPlus, 'Aumentar'),
        ],
      ),
    );
  }
}

class _PromoBox extends StatefulWidget {
  const _PromoBox();

  @override
  State<_PromoBox> createState() => _PromoBoxState();
}

class _PromoBoxState extends State<_PromoBox> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Mostra o cupom já aplicado ao abrir a sacola.
    final promo = AppScope.read(context).promo;
    if (promo != null) _controller.text = promo;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final state = AppScope.read(context);
    FocusScope.of(context).unfocus();
    if (state.promo != null) {
      state.clearPromo();
      _controller.clear();
      showToast(context, 'Cupom removido');
      return;
    }
    final code = _controller.text;
    if (code.trim().isEmpty) {
      showToast(context, 'Digite um código promocional');
    } else if (state.applyPromo(code)) {
      showToast(context, 'Cupom aplicado!');
    } else {
      showToast(context, 'Código inválido. Tente PILULEMA10');
    }
  }

  @override
  Widget build(BuildContext context) {
    final promo = AppScope.of(context).promo;

    return SurfaceBox(
      radius: AppRadius.md,
      borderColor: promo != null ? AppColors.primary : AppColors.border,
      padding: const EdgeInsets.only(left: 15, right: 6),
      height: 45,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              readOnly: promo != null,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: AppText.body(size: 12.3),
              cursorColor: AppColors.primary,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: 'Código promocional',
                hintStyle: AppText.body(size: 12.3, color: AppColors.muted),
              ),
            ),
          ),
          TextButton(
            onPressed: _submit,
            child: Text(
              promo != null ? 'REMOVER' : 'APLICAR',
              style: AppText.display(size: 14.3, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.totals;

    Widget row(String label, String value, {bool accent = false}) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppText.body(size: 14.3, color: AppColors.muted)),
              Text(value, style: AppText.display(size: 14.3, color: accent ? AppColors.primary : AppColors.text)),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Resumo do Pedido', style: AppText.display(size: 16.4)),
        const SizedBox(height: AppSpace.md),
        row('Subtotal', brl(t.subtotal)),
        if (t.discount > 0) row('Desconto (${state.promo})', '- ${brl(t.discount)}', accent: true),
        row('Entrega / Frete', 'GRÁTIS', accent: true),
        row('Taxa de Processamento', brl(t.fee)),
        const AppDivider(),
        const SizedBox(height: AppSpace.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Total Geral', style: AppText.display(size: 16.4)),
            Text(brl(t.total), style: AppText.display(size: 20.5, weight: FontWeight.w900, color: AppColors.primary)),
          ],
        ),
      ],
    );
  }
}
