class Product {
  const Product({
    required this.id,
    required this.name,
    required this.short,
    required this.title,
    required this.colorway,
    required this.colors,
    required this.price,
    required this.image,
    required this.description,
    required this.featuredRank,
    this.hero,
    this.soldOut = const [],
    this.trending,
    this.featured = false,
  });

  final String id;

  /// Nome exibido nos cards (ex.: "Air Jordan 3 Retro").
  final String name;

  /// Nome curto usado na sacola e nos favoritos.
  final String short;

  /// Título completo da tela de detalhe.
  final String title;
  final String colorway;
  final String colors;
  final double price;
  final String image;
  final String? hero;
  final String description;
  final List<int> soldOut;

  /// Posição no carrossel "Em Alta" (null = não aparece).
  final int? trending;

  /// Ordem no filtro "Destaque".
  final int featuredRank;

  /// Lançamento da semana (card grande da home).
  final bool featured;

  bool isAvailable(int size) => !soldOut.contains(size);
}

class CartItem {
  CartItem({required this.productId, required this.size, this.qty = 1});

  final String productId;
  final int size;
  int qty;

  Map<String, dynamic> toJson() => {'productId': productId, 'size': size, 'qty': qty};

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        productId: json['productId'] as String,
        size: json['size'] as int,
        qty: json['qty'] as int,
      );
}

class Order {
  const Order({
    required this.id,
    required this.date,
    required this.status,
    required this.label,
    this.total,
  });

  final String id;
  final String date;
  final String status;
  final String label;
  final double? total;

  bool get isDone => status == 'CONCLUÍDO';

  Map<String, dynamic> toJson() =>
      {'id': id, 'date': date, 'status': status, 'label': label, 'total': total};

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        date: json['date'] as String,
        status: json['status'] as String,
        label: json['label'] as String,
        total: (json['total'] as num?)?.toDouble(),
      );
}

class CartTotals {
  const CartTotals({
    required this.subtotal,
    required this.discount,
    required this.fee,
    required this.shipping,
  });

  final double subtotal;
  final double discount;
  final double fee;
  final double shipping;

  double get total => subtotal - discount + fee + shipping;
}
