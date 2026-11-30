import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

enum SortMode { featured, lowest, highest }

extension on SortMode {
  String get label => switch (this) {
        SortMode.featured => 'Destaque',
        SortMode.lowest => 'Menor preço',
        SortMode.highest => 'Maior preço',
      };
}

/// Lançamentos / catálogo (Figma: iphone-17-pro-max-listing).
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  SortMode _sort = SortMode.featured;
  int? _size;
  bool _priceRange = false;
  bool _inStock = false;

  bool get _hasFilters => _size != null || _priceRange || _inStock || _sort != SortMode.featured;

  List<Product> get _products {
    var list = [...Catalog.products];
    if (_priceRange) list = list.where((p) => p.price >= 625 && p.price <= 1250).toList();
    if (_size != null) list = list.where((p) => p.isAvailable(_size!)).toList();
    if (_inStock) list = list.where((p) => p.soldOut.length < Catalog.sizes.length).toList();

    switch (_sort) {
      case SortMode.lowest:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortMode.highest:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortMode.featured:
        list.sort((a, b) => a.featuredRank.compareTo(b.featuredRank));
        // O exclusivo da semana já aparece na home: vai para o fim da grade.
        if (!_hasFilters) list = [...list.where((p) => !p.featured), ...list.where((p) => p.featured)];
    }
    return list;
  }

  void _cycleSort() {
    setState(() => _sort = SortMode.values[(_sort.index + 1) % SortMode.values.length]);
  }

  void _clear() {
    setState(() {
      _sort = SortMode.featured;
      _size = null;
      _priceRange = false;
      _inStock = false;
    });
  }

  Future<void> _openFilters() async {
    var sort = _sort;
    int? size = _size;
    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Filtros', style: AppText.display(size: 20, weight: FontWeight.w800)),
                const SizedBox(height: 18),
                Text('Ordenar por', style: AppText.display(size: 14.3)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in SortMode.values)
                      PillChip(label: m.label, active: sort == m, onTap: () => setSheet(() => sort = m)),
                  ],
                ),
                const SizedBox(height: 18),
                Text('Tamanho (BR)', style: AppText.display(size: 14.3)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    PillChip(label: 'Todos', active: size == null, onTap: () => setSheet(() => size = null)),
                    for (final s in Catalog.sizes)
                      PillChip(label: '$s', active: size == s, onTap: () => setSheet(() => size = s)),
                  ],
                ),
                const SizedBox(height: 24),
                PrimaryButton(label: 'VER RESULTADOS', onPressed: () => Navigator.pop(context, true)),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context, false);
                      _clear();
                    },
                    child: Text('Limpar filtros', style: AppText.body(weight: FontWeight.w600, color: AppColors.primary)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (apply == true) {
      setState(() {
        _sort = sort;
        _size = size;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = _products;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpace.gutter, AppSpace.gutter, AppSpace.gutter, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Lançamentos', style: AppText.display(size: 24.5, weight: FontWeight.w800)),
                    IconSurfaceButton(
                      icon: Icons.tune,
                      tooltip: 'Filtros',
                      size: 38,
                      iconSize: 20.5,
                      bordered: true,
                      radius: AppRadius.sm,
                      onTap: _openFilters,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xl),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    PillChip(label: _sort.label, active: true, onTap: _cycleSort),
                    PillChip(
                      label: _size == null ? 'Todos os Tamanhos' : 'Tamanho $_size',
                      active: _size != null,
                      onTap: _openFilters,
                    ),
                    PillChip(
                      label: r'R$ 625 - R$ 1.250',
                      active: _priceRange,
                      onTap: () => setState(() => _priceRange = !_priceRange),
                    ),
                    PillChip(
                      label: 'Em Estoque',
                      active: _inStock,
                      onTap: () => setState(() => _inStock = !_inStock),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xl),
              ],
            ),
          ),
        ),
        if (products.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.search,
              message: 'Nenhum par encontrado com esses filtros.',
              action: PillChip(label: 'Limpar filtros', active: true, onTap: _clear),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.gutter),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpace.lg,
                crossAxisSpacing: AppSpace.lg,
                mainAxisExtent: 232,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) => ProductCard(product: products[i]),
                childCount: products.length,
              ),
            ),
          ),
      ],
    );
  }
}
