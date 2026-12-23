# Mapa do código

Onde fica cada parte do Protection Tools, por área. Abrir antes de varrer
pastas. Atualizar no mesmo PR quando um módulo for criado, movido ou mudar de
tamanho de forma relevante. Os nomes das áreas são os usados nos commits
(`tipo(área): resumo`).

## dominio

Catálogo de curvas e cálculo 50/51, em Dart puro.

- Código: `lib/domain/curve_definition.dart` (`CurveKind`,
  `CurveDefinition` e o catálogo IEC/ANSI),
  `lib/domain/protection_calculator.dart` (`ProtectionSettings`,
  `OperatingFunction`, `OperatingResult`, `CurvePoint`,
  `ProtectionCalculator`: conversão por RTC, tempos 51 e 50, decisão e
  pontos da curva).
- Testes: `test/protection_calculator_test.dart` (4 testes na v0.1.0).
- Especificação: [`ESPECIFICACAO.md`](ESPECIFICACAO.md) §5 a §9 e §13.
- Regra: [`../.claude/rules/dominio.md`](../.claude/rules/dominio.md).

## interface

Tela, entradas e gráfico de seletividade.

- Código: `lib/main.dart` (`ProtectionToolsApp`, `OvercurrentScreen`, painel
  de parâmetros `_Controls` e `_ChartPanel`),
  `lib/ui/selectivity_chart.dart` (`SelectivityChart` e o `CustomPainter`
  logarítmico).
- Testes: nenhum teste de widget ainda.
- Especificação: [`ESPECIFICACAO.md`](ESPECIFICACAO.md) §10 a §12.
- Regra: [`../.claude/rules/interface.md`](../.claude/rules/interface.md).

## plataformas

Projetos nativos gerados pelo `flutter create`.

- `android/`: identificador provisório `com.example.protection_tools` em
  `android/app/build.gradle.kts`; assinatura de depuração.
- `windows/`: runner Win32 padrão.
- Ambiente e builds: [`INSTALACAO.md`](INSTALACAO.md).

## releases

- `releases/v<versão>/RELEASE_NOTES.md`: registro histórico de cada versão,
  não reescrito. APK e ZIP ficam só na máquina local (fora do Git).

## referencias

- `references/`: curvas de fabricantes, PDFs de diferencial e planilhas de
  coordenação e ensaio. Material de terceiros, local e fora do Git. Ler só a
  página ou aba necessária e não copiar conteúdo para o repositório.

## claude-code

- Arquivos: [`../CLAUDE.md`](../CLAUDE.md), `.claude/rules/`,
  `.claude/agents/` (`revisor-codigo`, `executor-testes`,
  `consultor-spec`), `.claude/hooks/` (`readonly-git.mjs`,
  `lint-edited.mjs`) e `.claude/settings.json`.
- Testes: `test/claude_code_guards_test.dart` (exige Node.js; sem ele, os
  testes do hook são ignorados).

## documentacao

- [`../README.md`](../README.md): visão geral e como rodar.
- [`ESPECIFICACAO.md`](ESPECIFICACAO.md): produto, equações e roadmap.
- [`INSTALACAO.md`](INSTALACAO.md): ambiente Flutter, builds e diagnóstico.
- Este arquivo.

## Arquivos grandes

Nenhum arquivo de código passa de 400 linhas na v0.1.0. O mais próximo é
`lib/main.dart` (371 linhas); ler por intervalo e planejar a divisão quando
crescer.
