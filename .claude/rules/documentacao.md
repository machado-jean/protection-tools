---
paths:
  - "**/*.md"
---

# Documentação

Resumo da pedra fundamental (nota `20-Areas/Desenvolvimento de software` do
vault).

- Prosa quebrada em 80 colunas, de preferência no fim de frases ou orações.
  Tabelas, URLs e código podem passar.
- Limites: `CLAUDE.md` até 200 linhas, regras até ~60, agentes até ~80,
  documentos com meta de 400 e divisão ao passar de 500.
- Acima de 100 linhas, abrir com resumo e lista de seções; títulos únicos que
  funcionem como sumário em `grep -n '^#'`.
- Um propósito por arquivo (guia, referência, explicação ou instrução de
  agente) e uma fonte por fato: apontar para o canônico em vez de copiar.
- Instruções concretas e verificáveis, com o motivo quando não for óbvio, em
  linguagem normal e sem caixa alta para ênfase.
- Um termo por conceito; sem "recentemente": usar versão ou data explícita.
- Caminhos com barra normal, links com texto descritivo e blocos de código
  com a linguagem.
- Documento e código mudam no mesmo PR; módulo novo entra em
  `docs/code-map.md`.
- Não reescrever registros históricos, como `releases/*/RELEASE_NOTES.md`.
