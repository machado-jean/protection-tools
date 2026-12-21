# CLAUDE.md — Protection Tools

Instruções do Claude Code para este repositório. É a fonte principal das
instruções de agente (não há `AGENTS.md`). O detalhe fica em `.claude/rules/`,
que carrega sozinho quando um arquivo da área é lido, e em `docs/`.

## Produto e stack

Calculadora offline de apoio a ensaios e análises de proteção elétrica. A
v0.1.0 (avaliação interna) cobre sobrecorrente 50/51: RTC, curvas IEC/ANSI,
curva resultante em gráfico de seletividade e tempo esperado para a corrente
injetada. Diferencial e ensaio de curto estão no roadmap
([`docs/ESPECIFICACAO.md`](docs/ESPECIFICACAO.md) §15).

Flutter 3.x · Dart · `flutter_test` · `flutter_lints`. Alvos: Windows x64 e
Android, com a mesma importância. Sem banco, conta, servidor ou internet, e
sem dependência externa nova sem aprovação do usuário.

## Arquitetura

- `lib/domain/`: catálogo de curvas e cálculo em Dart puro, sem importar
  Flutter. Toda regra de proteção mora aqui.
- `lib/ui/`: widgets e o gráfico (`CustomPainter`). Só desenha o que o
  domínio calcula.
- `lib/main.dart`: composição da tela e leitura das entradas.
- `test/`: testes do domínio com valores conhecidos.

Para achar onde algo está, abrir [`docs/code-map.md`](docs/code-map.md)
antes de varrer pastas.

## Economia de contexto

- Arquivos acima de 400 linhas: localizar com Grep e ler por intervalo. Os
  maiores estão listados em `docs/code-map.md`.
- Não ler `docs/ESPECIFICACAO.md` nem `docs/INSTALACAO.md` inteiros: usar
  `grep -n '^#'` e ler só a seção, ou delegar ao subagente `consultor-spec`.
- Delegar os gates ao `executor-testes` e a revisão do diff ao
  `revisor-codigo`; eles devolvem só o resumo.
- Não abrir `references/` (PDFs, planilhas e imagens pesadas) sem pedido
  explícito; ler só a página ou aba necessária.
- `/clear` entre tarefas diferentes e `/context` para ver o uso.

## Ciclo de trabalho (PDCA)

Toda tarefa começa com uma linha de classificação, como "Dificuldade 2: muda
a validação dos campos", que o usuário pode corrigir antes do Plan:

| Nível | Critério | Ciclo e modelos |
| --- | --- | --- |
| 1 · Simples | Um arquivo, texto, documentação ou correção pontual | Direto ao Do; Check só com `executor-testes` |
| 2 · Normal | Vários arquivos numa área, sem regra de proteção | PDCA completo, modelos padrão |
| 3 · Complexo | Equação, coeficiente ou decisão 50/51, novo módulo (diferencial, curto), mais de uma área ou `[BLOQUEANTE]` repetido | PDCA completo; recomendar `/model` mais forte ou `opusplan` |

A sessão principal orquestra o ciclo; nenhum hook troca o modelo, o
classificador só recomenda.

1. **Plan:** investigar em modo somente leitura (modo de plano ou subagente
   `Plan`) e apresentar arquivos, impactos e critérios de aceite. Aguardar a
   aprovação do usuário antes de editar.
2. **Do:** a sessão principal implementa só o aprovado. Mudança de escopo
   volta ao Plan.
3. **Check:** acionar em paralelo o `executor-testes` (gates e diff contra o
   plano) e o `revisor-codigo` (bugs, segurança, legibilidade). Falha de gate
   ou item `[BLOQUEANTE]` volta ao Do; `[SUGESTÃO]` fica a critério do
   usuário.
4. **Act:** registrar cada falha do Check numa linha de
   `.local/agent-failures.md` (data, agente, categoria, causa raiz). Achar a
   causa com os 5 Porquês, sem parar no sintoma. A cada dez registros, as
   duas categorias mais frequentes (Pareto) viram regra em `.claude/rules/`,
   teste ou hook, sem inflar este arquivo.

Hook à prova de erro: depois de cada Edit ou Write em `.dart` de `lib/` ou
`test/`, `.claude/hooks/lint-edited.mjs` roda `dart analyze` só nesse arquivo
(cerca de 3 s) e devolve os problemas na hora.

Dois erros do mesmo tipo no mesmo agente, em tarefas parecidas, indicam subir
o `model:` dele um nível. Contradição ou esquecimento na sessão costuma ser
contexto cheio: `/clear` antes de trocar de modelo. Medir com `/cost`.

## Comandos e Definition of Done

Rodar na raiz, no PowerShell:

| Mudança | Comando mínimo |
| --- | --- |
| Qualquer `.dart` | `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, `flutter test` |
| Interface ou gráfico | os anteriores e `flutter run -d windows` com conferência visual |
| Build de release | `flutter build windows --release` e `flutter build apk --release` (em segundo plano) |
| Antes do Pull Request | todos os gates acima e `git diff --check` |

Feito significa: gates verdes sem avisos, teste novo para cada regra ou curva
nova, documentação atualizada no mesmo PR e nenhuma afirmação de que algo
funciona sem ter rodado a verificação. Ambiente: [`docs/INSTALACAO.md`](docs/INSTALACAO.md).

## Git e GitHub

- Remoto: `github.com/machado-jean/protection-tools` (público).
- `main` só recebe Pull Request: branch temática (`feat/`, `fix/`,
  `refactor/`, `docs/`, `chore/`, `test/`), gates verdes e squash merge.
- Commits `tipo(área): resumo`, com as áreas de `docs/code-map.md`
  (`feat(dominio): ...`).
- Commit, push, merge, tag, release e mudanças no GitHub só com autorização
  explícita. Force-push é proibido.
- Refactor é mecânico: mover código sem mudar comportamento, um arquivo por
  PR, com os mesmos totais de testes antes e depois.

## Proibições permanentes

- Versionar `references/`, `releases/**/*.apk`, `releases/**/*.zip`, dados de
  ensaio real ou material de empregador e cliente. O repositório é público.
- Ler, exibir ou versionar segredos, keystores e `key.properties`.
- Importar Flutter em `lib/domain/` ou calcular regra de proteção na
  interface.
- Alterar equação, coeficiente ou decisão 50/51 sem teste com valor de
  referência citado.
- Tratar o APK como pronto para loja: o identificador
  `com.example.protection_tools` e a assinatura de depuração são provisórios.

## Esperas longas

Builds, `flutter create`, instaladores e CI rodam em segundo plano
(`run_in_background`) e avisam ao terminar, sem polling nem `sleep`. Para o
CI, `gh run watch <id> --exit-status` em segundo plano. Ler só o fim da saída.
Prompts interativos (UAC, licenças do Android) ficam com o usuário.

## Documentação e registro

- Regras de escrita em `.claude/rules/documentacao.md`.
- Decisões, registro e pendências ficam no vault
  (`10-Projetos/Protection Tools/`), não no repositório.
