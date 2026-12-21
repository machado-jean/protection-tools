---
paths:
  - "lib/main.dart"
  - "lib/ui/**"
---

# Interface e gráfico

Canônico: [`docs/ESPECIFICACAO.md`](../../docs/ESPECIFICACAO.md) §10 a §12.

- A interface lê entradas, chama `ProtectionCalculator` e desenha. Nenhuma
  equação ou decisão 50/51 aqui.
- Layout responsivo: parâmetros à esquerda no desktop; uma coluna com os
  parâmetros acima do gráfico quando faltar largura (Android).
- Campos numéricos aceitam vírgula e ponto e abrem teclado numérico. Valor
  inválido é sinalizado no próprio campo e não entra no cálculo.
- Gráfico em `CustomPainter`, eixos logarítmicos, tempo em segundos. Tempo
  zero é desenhado no limite inferior sem mudar o texto de 0 ms.
- Transição vertical no pickup da 50 representa a troca de função, não reset.
- Corrente injetada: linha pontilhada sempre visível; marcador só quando há
  atuação.
- Sem biblioteca de gráfico externa sem aprovação.
- `lib/main.dart` tem 371 linhas: ao passar de 400, planejar a divisão em
  `lib/ui/` num refactor mecânico separado.
- Mudança visual exige `flutter run -d windows` e conferência na tela antes
  de declarar pronto; quando possível, também num aparelho Android.
