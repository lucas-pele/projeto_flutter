# Pilulema Sneakers (Flutter)

App mobile em **Dart/Flutter** gerado a partir do protótipo do Figma **Pilulema Sneakers – OG**.
Roda em Android e iOS.

| Splash | Início | Catálogo | Produto | Sacola | Perfil |
|---|---|---|---|---|---|
| ![](docs/figma/01-splash.png) | ![](docs/figma/02-home.png) | ![](docs/figma/03-catalogo.png) | ![](docs/figma/04-produto.png) | ![](docs/figma/05-carrinho.png) | ![](docs/figma/06-perfil.png) |

*(telas de referência exportadas do Figma)*

## Primeira vez: rodar o app

> Pré-requisito: [Flutter instalado](https://docs.flutter.dev/get-started/install) (3.24 ou mais novo).
> Confira com `flutter doctor`.

```bash
cd pilulema_sneakers_flutter

# 1) Gera as pastas android/ e ios/ (não mexe no código que já existe)
flutter create . --org br.com.pilulema --project-name pilulema_sneakers --platforms=android,ios

# 2) Baixa as dependências
flutter pub get

# 3) (opcional, mas recomendado) imagens em alta resolução do Figma
bash scripts/baixar-assets.sh

# 4) Roda no emulador ou no celular conectado
flutter run
```

Para ver os aparelhos disponíveis, rode `flutter devices`.

### Ajustes depois do `flutter create`

No arquivo `android/app/src/main/AndroidManifest.xml`:

- Adicione a permissão de internet logo acima de `<application`. Sem ela, a versão de release no Android não baixa as fontes.
  ```xml
  <uses-permission android:name="android.permission.INTERNET"/>
  ```
- Troque o nome que aparece embaixo do ícone: `android:label="Pilulema"`

No iOS, em `ios/Runner/Info.plist`, troque `CFBundleDisplayName` para `Pilulema`.

## O que funciona

- **Splash** → "Entrar na loja".
- **Início**: lançamento da semana, marcas e carrossel "Em Alta". Tudo é clicável.
- **Catálogo**: grade com filtros (ordenar, tamanho, faixa de preço, em estoque) e um painel de filtros.
- **Produto**: escolha de tamanho (os esgotados ficam bloqueados), favoritar e adicionar à sacola (o aviso tem o atalho "VER SACOLA").
- **Sacola**: alterar quantidade, remover (botão ou deslizar para a esquerda), cupom (`PILULEMA10` / `JORDAN15`), resumo calculado e finalizar pedido.
- **Perfil**: card VIP, pedidos (os novos aparecem aqui), favoritos com modo editar e "restaurar dados de demonstração".
- Carrinho, favoritos e pedidos ficam salvos no aparelho (`shared_preferences`).
- O botão voltar do Android leva para a aba Início antes de sair do app.

## Estrutura

```
lib/
├── main.dart                 # inicialização, tema e estado
├── navigation.dart           # abas (ShellNav) e abertura do detalhe
├── theme/app_theme.dart      # cores, espaçamentos e fontes do Figma
├── data/
│   ├── models.dart           # Product, CartItem, Order, CartTotals
│   └── catalog.dart          # produtos, preços, tamanhos e dados iniciais
├── state/app_state.dart      # carrinho, favoritos, pedidos (ChangeNotifier)
├── utils/format.dart         # formatação R$ e datas
├── widgets/
│   ├── common.dart           # botões, chips, caixas, imagens, toast
│   └── product_card.dart     # card de produto
└── screens/
    ├── splash_screen.dart
    ├── home_shell.dart       # 4 abas + barra inferior
    ├── home_screen.dart
    ├── catalog_screen.dart
    ├── product_screen.dart
    ├── cart_screen.dart
    └── profile_screen.dart
assets/images/                # fotos dos produtos
scripts/baixar-assets.sh      # baixa imagens originais do Figma
test/                         # testes de regras (carrinho, cupom, pedido…)
```

## Testes

```bash
flutter test
```

## Imagens

O projeto já inclui as fotos dos produtos em baixa resolução. O script
`scripts/baixar-assets.sh` troca pelas originais e adiciona o **fundo da splash**
e a **foto do card "Lançamento da semana"**. Sem essas duas, aparece um degradê
escuro no lugar.

> Os links do Figma no script valem só ~7 dias a partir de 30/11/2026. Se expirarem,
> exporte as imagens no Figma com os mesmos nomes e salve em `assets/images/`.

## Fontes

O app usa **Outfit** e **Geist** pelo pacote `google_fonts`, que baixa as fontes na
primeira abertura (precisa de internet uma vez). Se a sua versão do pacote não tiver
a Geist, o app usa a Inter no lugar, automaticamente.

## Tokens de design

| Token | Valor |
|---|---|
| Fundo | `#0A0A0C` |
| Superfície | `#141418` / `#1D1D24` |
| Borda | `#24242C` |
| Primária | `#795A91` |
| Texto secundário | `#8A8A93` |
| Fontes | Outfit (títulos) · Geist (textos) |

## Gerar o app para instalar

```bash
flutter build apk --release        # Android (.apk em build/app/outputs/flutter-apk/)
flutter build ipa                  # iOS (precisa de Mac + Xcode + conta Apple)
```

## Próximos passos sugeridos

- Trocar `lib/data/catalog.dart` por uma API real.
- Integrar um checkout de verdade (hoje o pedido é simulado).
- Ícone do app: usar o pacote `flutter_launcher_icons` com `assets/images/app_icon.png`.
