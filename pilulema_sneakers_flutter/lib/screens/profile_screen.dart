import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../navigation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'home_screen.dart' show Avatar;

/// Perfil do usuário (Figma: iphone-17-pro-max-profile).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editingFavorites = false;

  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Restaurar dados?', style: AppText.display(size: 18)),
        content: Text(
          'Carrinho, favoritos e pedidos voltam ao estado do protótipo.',
          style: AppText.body(size: 14, color: AppColors.muted),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Restaurar')),
        ],
      ),
    );
    if (ok == true && mounted) {
      AppScope.read(context).reset();
      showToast(context, 'Dados restaurados');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final favorites = state.favorites.map(Catalog.byId).whereType<Product>().toList();

    return ListView(
      padding: const EdgeInsets.all(AppSpace.gutter),
      children: [
        const _VipCard(),
        const SizedBox(height: AppSpace.gutter),

        // Pedidos
        Text('Pedidos Recentes', style: AppText.display(size: 16.4)),
        const SizedBox(height: AppSpace.lg),
        for (final o in state.orders) ...[
          _OrderTile(order: o),
          const SizedBox(height: AppSpace.sm),
        ],
        const SizedBox(height: AppSpace.lg),

        // Favoritos
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Seus Favoritos', style: AppText.display(size: 16.4)),
            if (favorites.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => _editingFavorites = !_editingFavorites),
                child: Text(
                  _editingFavorites ? 'Concluir' : 'Editar',
                  style: AppText.body(size: 13.3, color: AppColors.primary),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        if (favorites.isEmpty)
          const SurfaceBox(
            child: EmptyState(
              icon: Icons.favorite_border,
              message: 'Toque no coração de um tênis para salvá-lo aqui.',
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: favorites.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpace.lg,
              mainAxisSpacing: AppSpace.lg,
              mainAxisExtent: 168,
            ),
            itemBuilder: (_, i) => _FavoriteCard(
              product: favorites[i],
              editing: _editingFavorites,
              onRemove: () => state.toggleFavorite(favorites[i].id),
            ),
          ),
        const SizedBox(height: AppSpace.gutter),
        Center(
          child: TextButton(
            onPressed: _confirmReset,
            child: Text(
              'Restaurar dados de demonstração',
              style: AppText.body(size: 12, weight: FontWeight.w500, color: AppColors.muted),
            ),
          ),
        ),
      ],
    );
  }
}

class _VipCard extends StatelessWidget {
  const _VipCard();

  @override
  Widget build(BuildContext context) {
    return SurfaceBox(
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        children: [
          Row(
            children: [
              const Avatar(size: 65.5),
              const SizedBox(width: AppSpace.lg),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Catalog.userName, style: AppText.display(size: 18.4, weight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(Catalog.userSince, style: AppText.body(size: 12.3, color: AppColors.muted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          const AppDivider(),
          const SizedBox(height: AppSpace.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10.2, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                child: Text(
                  Catalog.userTier,
                  style: AppText.display(size: 11.3, weight: FontWeight.w900, color: AppColors.onPrimary),
                ),
              ),
              Text(Catalog.userPoints, style: AppText.body(size: 12.3, color: AppColors.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return SurfaceBox(
      radius: AppRadius.md,
      child: Row(
        children: [
          Container(
            width: 41,
            height: 41,
            decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: const Icon(Icons.inventory_2_outlined, size: 20.5, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pedido #${order.id}', style: AppText.display(size: 14.3)),
                const SizedBox(height: 4),
                Text(
                  '${order.label} ${order.date}${order.total != null ? ' · ${brl(order.total!)}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(size: 12.3, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Text(
            order.status,
            style: AppText.display(size: 14.3, color: order.isDone ? AppColors.primary : AppColors.muted2),
          ),
        ],
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({required this.product, required this.editing, required this.onRemove});

  final Product product;
  final bool editing;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => openProduct(context, product.id),
      child: Stack(
        fit: StackFit.expand,
        children: [
          SurfaceBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppImage(
                    Catalog.favoriteImages[product.id] ?? product.image,
                    radius: AppRadius.sm,
                    width: double.infinity,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  product.short,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(size: 13.3),
                ),
                const SizedBox(height: 2),
                Text(
                  brl(product.price),
                  style: AppText.display(size: 12.3, weight: FontWeight.w800, color: AppColors.primary),
                ),
              ],
            ),
          ),
          if (editing)
            Positioned(
              top: 6,
              right: 6,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.close, size: 16, color: AppColors.onPrimary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
