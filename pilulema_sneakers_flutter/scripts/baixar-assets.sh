#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Baixa as imagens ORIGINAIS (alta resolução) do Figma para assets/images/.
#
# O projeto já vem com as fotos dos produtos em baixa resolução. Este script
# troca pelas originais e adiciona as 2 imagens que faltam:
#   - splash-bg.png      (fundo da tela de abertura)
#   - featured-bred.png  (card "Lançamento da semana" da home)
#
# ATENÇÃO: os links do Figma são temporários (valem ~7 dias a partir de
# 30/11/2026). Se expirarem, exporte as imagens direto do Figma com os mesmos
# nomes de arquivo e coloque em assets/images/.
#
# Uso:  bash scripts/baixar-assets.sh
# ---------------------------------------------------------------------------
set -euo pipefail
cd "$(dirname "$0")/../assets/images"

BASE="https://www.figma.com/api/mcp/asset"
ok=0; fail=0

baixar () {
  local nome="$1" id="$2"
  if curl -fsSL -o "$nome.tmp" "$BASE/$id"; then
    mv "$nome.tmp" "$nome"; echo "  ✓ $nome"; ok=$((ok+1))
  else
    rm -f "$nome.tmp"; echo "  ✗ $nome (link expirado?)"; fail=$((fail+1))
  fi
}

echo "Baixando imagens do Figma…"
baixar splash-bg.png             1c548e40-427e-47ae-b353-2e57ef866f1b.png
baixar featured-bred.png         1287c2c5-3782-4a26-8ee6-4b6ad98fa741.png
baixar avatar.png                196f650b-738d-4771-a7f6-c3f64899a920.png
baixar travis.png                718b9bd0-49c9-408f-80ca-65bea8dec251.png
baixar aj4-thunder.png           53dd4dbb-1057-4b72-bd05-67b6c303dd2b.png
baixar aj1-green-glow.png        00ad8ec1-116a-4b40-ad66-a2db7e79021a.png
baixar aj1-court-purple.png      f8d7113a-b35f-4869-9bc9-f7e2db66fd9e.png
baixar aj3-white-cement.png      89f24d20-c9be-443b-bf6a-23bd8c800ce5.png
baixar aj3-white-cement-hero.png 31ca860b-176d-408a-b77f-86e2cdcf2d21.png
baixar aj4-bred.png              828ff23a-78f3-466b-b4b8-6440bfd5b251.png
baixar aj1-green-glow-court.png  2f2f0da6-6ab1-4f28-85b7-a46cf0c0b8a0.png
baixar aj1-low-bw.png            ff357f82-d6a4-451e-b46a-04ca729cc4af.png

echo "Pronto: $ok baixadas, $fail com erro."
