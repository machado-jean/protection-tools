---
paths:
  - "lib/domain/**"
  - "test/**"
---

# Domínio de cálculo

Canônico: [`docs/ESPECIFICACAO.md`](../../docs/ESPECIFICACAO.md) §5 a §9 e
§13. Ler só a seção necessária.

- Dart puro: nada de `package:flutter` em `lib/domain/`. O motivo é testar as
  equações sem interface e reaproveitar o núcleo em diferencial e curto.
- Equação da 51: `t = (A·dial + K1)/(M^P − Q) + B·dial + K2 + delay51`, com
  `M = I/Ipickup`. Se `M <= 1`, a 51 não atua (o pickup exato não gera tempo).
- 50: atua se `I >= pickup50`, com `t50 = delay50`; delay zero continua 0 ms.
- Resultado: menor tempo válido entre 51 e 50; em empate, a 50 é a
  identificada.
- Internamente, correntes normalizadas para o secundário (`I/RTC`).
- Nunca devolver `NaN`, infinito ou tempo negativo ao gráfico; entrada
  inválida é rejeitada, não convertida em zero em silêncio.
- Curva nova ou coeficiente alterado: teste com pelo menos um valor de
  referência e a fonte citada no teste (norma ou catálogo do fabricante).
- Novo módulo (diferencial, curto): fórmulas e casos conhecidos documentados
  e testados antes de qualquer tela.
- Testes com nome em português descrevendo o comportamento, como os de
  `test/protection_calculator_test.dart`.
