import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../utils/format.dart';

/// Estado global: carrinho, favoritos, pedidos e cupom.
/// Tudo é salvo no aparelho com shared_preferences.
class AppState extends ChangeNotifier {
  AppState({
    required this.cart,
    required this.favorites,
    required this.orders,
    this.promo,
    SharedPreferences? prefs,
  }) : _prefs = prefs;

  static const _storageKey = 'pilulema:v1';
  final SharedPreferences? _prefs;

  final List<CartItem> cart;
  final List<String> favorites;
  final List<Order> orders;
  String? promo;

  /// Estado igual ao protótipo do Figma (sem persistência) — usado nos testes.
  factory AppState.initial({SharedPreferences? prefs}) => AppState(
        cart: Catalog.initialCart(),
        favorites: Catalog.initialFavorites(),
        orders: List.of(Catalog.initialOrders()),
        prefs: prefs,
      );

  /// Carrega o estado salvo no aparelho (ou o estado inicial).
  static Future<AppState> load() async {
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        return AppState(
          cart: (json['cart'] as List).map((e) => CartItem.fromJson(e as Map<String, dynamic>)).toList(),
          favorites: (json['favorites'] as List).cast<String>().toList(),
          orders: (json['orders'] as List).map((e) => Order.fromJson(e as Map<String, dynamic>)).toList(),
          promo: json['promo'] as String?,
          prefs: prefs,
        );
      }
    } catch (_) {
      // Dados corrompidos ou plugin indisponível: começa do zero.
    }
    return AppState.initial(prefs: prefs);
  }

  void _save() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setString(
      _storageKey,
      jsonEncode({
        'cart': cart.map((e) => e.toJson()).toList(),
        'favorites': favorites,
        'orders': orders.map((e) => e.toJson()).toList(),
        'promo': promo,
      }),
    );
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  // ---------------- Carrinho ----------------

  int get cartCount => cart.fold(0, (sum, i) => sum + i.qty);

  List<({CartItem item, Product product})> get cartItems => [
        for (final i in cart)
          if (Catalog.byId(i.productId) case final p?) (item: i, product: p),
      ];

  void addToCart(String productId, int size) {
    final idx = cart.indexWhere((i) => i.productId == productId && i.size == size);
    if (idx >= 0) {
      cart[idx].qty += 1;
    } else {
      cart.add(CartItem(productId: productId, size: size));
    }
    _changed();
  }

  void setQty(CartItem item, int qty) {
    if (qty <= 0) {
      cart.remove(item);
    } else {
      item.qty = min(qty, 9);
    }
    _changed();
  }

  void remove(CartItem item) {
    cart.remove(item);
    _changed();
  }

  bool applyPromo(String code) {
    final c = code.trim().toUpperCase();
    if (Catalog.promoCodes.containsKey(c)) {
      promo = c;
      _changed();
      return true;
    }
    return false;
  }

  void clearPromo() {
    promo = null;
    _changed();
  }

  CartTotals get totals {
    final subtotal = cartItems.fold<double>(0, (s, e) => s + e.product.price * e.item.qty);
    final rate = promo == null ? 0.0 : (Catalog.promoCodes[promo] ?? 0.0);
    return CartTotals(
      subtotal: subtotal,
      discount: subtotal * rate,
      fee: subtotal > 0 ? Catalog.processingFee : 0,
      shipping: 0,
    );
  }

  /// Finaliza o pedido: cria o pedido no perfil e esvazia a sacola.
  Order checkout() {
    final order = Order(
      id: 'PL-${10000 + Random().nextInt(89999)}',
      date: shortDate(DateTime.now()),
      status: 'PROCESSANDO',
      label: 'Realizado em',
      total: totals.total,
    );
    orders.insert(0, order);
    cart.clear();
    promo = null;
    _changed();
    return order;
  }

  // ---------------- Favoritos ----------------

  bool isFavorite(String id) => favorites.contains(id);

  /// Retorna true se o produto passou a ser favorito.
  bool toggleFavorite(String id) {
    final added = !favorites.remove(id);
    if (added) favorites.add(id);
    _changed();
    return added;
  }

  /// Volta aos dados de demonstração do protótipo.
  void reset() {
    cart
      ..clear()
      ..addAll(Catalog.initialCart());
    favorites
      ..clear()
      ..addAll(Catalog.initialFavorites());
    orders
      ..clear()
      ..addAll(Catalog.initialOrders());
    promo = null;
    _changed();
  }
}

/// Disponibiliza o [AppState] para a árvore de widgets.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  /// Lê o estado e reconstrói o widget quando ele mudar.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Lê o estado sem se inscrever (use em callbacks).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
