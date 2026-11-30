// Este arquivo substitui o teste padrão gerado pelo `flutter create`
// (que procura um `MyApp` que não existe neste projeto).
import 'package:flutter_test/flutter_test.dart';
import 'package:pilulema_sneakers/data/catalog.dart';
import 'package:pilulema_sneakers/navigation.dart';

void main() {
  test('navegação entre abas guarda a aba anterior', () {
    ShellNav.go(AppTab.catalog);
    ShellNav.go(AppTab.cart);
    expect(ShellNav.current.value, AppTab.cart);
    expect(ShellNav.previous, AppTab.catalog);
  });

  test('catálogo tem o lançamento da semana e tamanhos do Figma', () {
    expect(Catalog.featuredProduct.id, 'aj4-bred-reimagined');
    expect(Catalog.sizes, [38, 39, 40, 41, 42, 43, 44, 45]);
    final aj3 = Catalog.byId('aj3-white-cement')!;
    expect(aj3.isAvailable(38), isFalse);
    expect(aj3.isAvailable(41), isTrue);
  });
}
