import 'models.dart';

/// Catálogo e dados iniciais (textos, preços e tamanhos vindos do Figma).
class Catalog {
  Catalog._();

  static const userName = 'User_test';
  static const userSince = 'Membro desde Dez 2023';
  static const userTier = 'NÍVEL ELITE VANGUARD';
  static const userPoints = '8,520 pts';
  static const avatar = 'assets/images/avatar.png';

  static const splashBackground = 'assets/images/splash-bg.png';
  static const featuredBackground = 'assets/images/featured-bred.png';

  static const sizes = [38, 39, 40, 41, 42, 43, 44, 45];

  static const double processingFee = 142.5;
  static const promoCodes = {'PILULEMA10': 0.10, 'JORDAN15': 0.15};

  static const products = <Product>[
    Product(
      id: 'aj3-white-cement',
      name: 'Air Jordan 3 Retro',
      short: 'AJ3 White Cement',
      title: 'Air Jordan 3 “White Cement”',
      colorway: 'White Cement',
      colors: 'Branco / Cinza',
      price: 1500,
      image: 'assets/images/aj3-white-cement.png',
      hero: 'assets/images/aj3-white-cement-hero.png',
      soldOut: [38, 45],
      trending: 2,
      featuredRank: 4,
      description:
          "O Air Jordan 3 'White Cement' combina branco, cinza e a icônica estampa de elefante em uma composição histórica. Versão revolucionária com a bolha de ar visível, mantendo a essência da linha Jordan.",
    ),
    Product(
      id: 'aj4-thunder',
      name: 'Air Jordan 4 Retro',
      short: 'AJ4 Thunder Yellow',
      title: 'Air Jordan 4 “Thunder”',
      colorway: 'Thunder',
      colors: 'Preto / Amarelo Tour',
      price: 1350,
      image: 'assets/images/aj4-thunder.png',
      soldOut: [40, 44],
      featuredRank: 1,
      description:
          "Cabedal em nobuck preto com detalhes em amarelo vibrante nas asas e no calcanhar. O AJ4 'Thunder' traz o contraste agressivo que marcou as ruas desde 2006.",
    ),
    Product(
      id: 'aj1-green-glow',
      name: 'AJ1 Retro High OG',
      short: 'AJ1 Green Glow',
      title: 'Air Jordan 1 High OG “Green Glow”',
      colorway: 'Green Glow',
      colors: 'Verde Menta / Preto / Branco',
      price: 900,
      image: 'assets/images/aj1-green-glow.png',
      soldOut: [42],
      featuredRank: 2,
      description:
          'Silhueta clássica de cano alto em couro premium com sobreposições em verde menta. Um tom fresco para a coleção, com o Wings logo no colarinho.',
    ),
    Product(
      id: 'aj1-court-purple',
      name: 'Air Jordan 1 Low',
      short: 'AJ1 Low Court Purple',
      title: 'Air Jordan 1 Low “Court Purple”',
      colorway: 'Court Purple',
      colors: 'Branco / Roxo / Preto',
      price: 625,
      image: 'assets/images/aj1-court-purple.png',
      featuredRank: 3,
      description:
          'Versão de cano baixo com base branca, Swoosh roxo intenso e acabamento em preto. Leve, versátil e pronta para o dia a dia.',
    ),
    Product(
      id: 'travis-aj1-low',
      name: 'Travis Scott x AJ1 Low',
      short: 'Travis x AJ1 Low',
      title: 'Travis Scott x Air Jordan 1 Low “Canary”',
      colorway: 'Amarelo Canário',
      colors: 'Amarelo Canário / Preto',
      price: 3550,
      image: 'assets/images/travis.png',
      soldOut: [38, 39, 44, 45],
      trending: 1,
      featuredRank: 5,
      description:
          'Colaboração com Swoosh invertido, camurça preta e sobreposições em amarelo canário. Tiragem limitada e altamente disputada.',
    ),
    Product(
      id: 'aj1-low-bw',
      name: 'Air Jordan 1 Low',
      short: 'AJ1 Low Black & White',
      title: 'Air Jordan 1 Low “Black & White”',
      colorway: 'Black & White',
      colors: 'Preto / Branco',
      price: 500,
      image: 'assets/images/aj1-low-bw.png',
      soldOut: [41],
      trending: 3,
      featuredRank: 6,
      description: "O 'Panda' em versão cano baixo: couro branco com sobreposições em preto. O par que combina com tudo.",
    ),
    Product(
      id: 'aj4-bred-reimagined',
      name: "AJ4 'Bred Reimagined'",
      short: 'AJ4 Bred Reimagined',
      title: 'Air Jordan 4 “Bred Reimagined”',
      colorway: 'Bred Reimagined',
      colors: 'Preto / Vermelho Fogo / Cinza',
      price: 1075,
      image: 'assets/images/aj4-bred.png',
      soldOut: [38],
      featured: true,
      featuredRank: 0,
      description:
          "O lendário 'Bred' reimaginado em couro premium no lugar do nobuck, com entressola envelhecida. Lançamento da semana, exclusivo Pilulema.",
    ),
  ];

  /// Imagens alternativas usadas só nos favoritos (como no Figma).
  static const favoriteImages = {
    'aj1-green-glow': 'assets/images/aj1-green-glow-court.png',
  };

  static Product? byId(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  static Product get featuredProduct => products.firstWhere((p) => p.featured);

  // Estado inicial (igual ao protótipo)
  static List<CartItem> initialCart() => [
        CartItem(productId: 'aj3-white-cement', size: 41),
        CartItem(productId: 'aj4-bred-reimagined', size: 41),
        CartItem(productId: 'aj4-thunder', size: 39),
      ];

  static List<String> initialFavorites() => ['aj1-green-glow', 'aj1-low-bw'];

  static List<Order> initialOrders() => const [
        Order(id: 'PL-94812', date: '24 Out, 2024', status: 'CONCLUÍDO', label: 'Entregue em'),
      ];
}
