import 'package:flutter_test/flutter_test.dart';
import 'package:pilulema_sneakers/state/app_state.dart';
import 'package:pilulema_sneakers/utils/format.dart';

void main() {
  group('brl', () {
    test('formata reais no padrão brasileiro', () {
      expect(brl(1500), r'R$ 1.500,00');
      expect(brl(4067.5), r'R$ 4.067,50');
      expect(brl(500), r'R$ 500,00');
      expect(brl(1234567.891), r'R$ 1.234.567,89');
    });
  });

  group('AppState', () {
    test('estado inicial igual ao protótipo do Figma', () {
      final s = AppState.initial();
      expect(s.cartCount, 3);
      expect(s.totals.subtotal, 3925);
      expect(s.totals.fee, 142.5);
      expect(s.totals.total, 4067.5);
      expect(s.favorites, ['aj1-green-glow', 'aj1-low-bw']);
    });

    test('adicionar o mesmo par/tamanho soma a quantidade', () {
      final s = AppState.initial();
      s.addToCart('aj4-thunder', 39);
      expect(s.cart.length, 3);
      expect(s.cartCount, 4);
      s.addToCart('aj4-thunder', 42);
      expect(s.cart.length, 4);
    });

    test('quantidade zero remove o item', () {
      final s = AppState.initial();
      final item = s.cart.first;
      s.setQty(item, 0);
      expect(s.cart.contains(item), isFalse);
      expect(s.cartCount, 2);
    });

    test('cupom aplica desconto e código inválido é recusado', () {
      final s = AppState.initial();
      expect(s.applyPromo('xpto'), isFalse);
      expect(s.applyPromo('pilulema10'), isTrue);
      expect(s.totals.discount, closeTo(392.5, 0.001));
      expect(s.totals.total, closeTo(3925 - 392.5 + 142.5, 0.001));
      s.clearPromo();
      expect(s.totals.discount, 0);
    });

    test('finalizar pedido esvazia a sacola e cria pedido', () {
      final s = AppState.initial();
      final order = s.checkout();
      expect(s.cart, isEmpty);
      expect(s.totals.total, 0);
      expect(s.orders.first.id, order.id);
      expect(order.total, 4067.5);
      expect(order.status, 'PROCESSANDO');
    });

    test('favoritar e desfavoritar', () {
      final s = AppState.initial();
      expect(s.toggleFavorite('aj4-thunder'), isTrue);
      expect(s.isFavorite('aj4-thunder'), isTrue);
      expect(s.toggleFavorite('aj4-thunder'), isFalse);
      expect(s.isFavorite('aj4-thunder'), isFalse);
    });

    test('reset volta aos dados de demonstração', () {
      final s = AppState.initial();
      s.checkout();
      s.reset();
      expect(s.cartCount, 3);
      expect(s.orders.length, 1);
    });
  });
}
