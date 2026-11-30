import 'package:flutter/material.dart';

import '../data/models.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'common.dart';

/// Card de produto usado no carrossel "Em Alta" e na grade do catálogo.
/// A altura vem do pai; a foto ocupa o espaço que sobra.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.width});

  final Product product;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => openProduct(context, product.id),
      child: SurfaceBox(
        width: width,
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppImage(product.image, radius: AppRadius.md, width: double.infinity),
            ),
            const SizedBox(height: AppSpace.md),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.display(size: 14.3, weight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              product.colorway,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(size: 12.3, color: AppColors.muted),
            ),
            const SizedBox(height: 4),
            Text(
              brl(product.price),
              style: AppText.display(size: 14.3, weight: FontWeight.w800, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
