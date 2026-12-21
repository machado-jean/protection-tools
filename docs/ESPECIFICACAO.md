# Especificação do Protection Tools

Referência funcional e técnica da calculadora 50/51 (v0.1.0) e do roadmap.
Leia só a seção necessária (`grep -n '^#' docs/ESPECIFICACAO.md`).

Seções: 1 Objetivo · 2 Público · 3 Escopo · 4 Tecnologia · 5 Conceitos e
unidades · 6 Parametrização geral · 7 Função 51 · 8 Função 50 · 9 Função
responsável · 10 Gráfico · 11 Interface · 12 Validações · 13 Testes mínimos ·
14 Arquitetura · 15 Roadmap · 16 Critérios de aceite do MVP.

## 1. Objetivo

O Protection Tools é uma calculadora técnica para auxiliar ensaios e análises de
proteção elétrica. A primeira versão concentra-se nas funções de sobrecorrente
temporizada 51 e instantânea 50, com visualização em gráfico de seletividade.

O produto deve funcionar inicialmente em computadores Windows e manter uma única
base de código que possa ser compilada posteriormente para Android.

## 2. Público e contexto de uso

O aplicativo é destinado a profissionais que parametrizam ou ensaiam relés de
proteção. O uso típico ocorre durante a preparação ou execução de um teste, quando
é necessário determinar rapidamente qual função deve atuar e qual é o tempo
esperado para uma corrente injetada.

## 3. Escopo da primeira versão

### 3.1 Incluído

- Cálculo das funções 51 e 50.
- Configuração de RTC pelo primário e secundário do TC.
- Valores de corrente referidos ao primário ou ao secundário.
- Seleção de curva para a função 51.
- Pickup, dial e delay adicional da função 51.
- Pickup e delay da função 50.
- Cálculo do tempo de atuação de cada função aplicável.
- Seleção automática do menor tempo como resultado.
- Gráfico corrente × tempo em escalas logarítmicas.
- Curva resultante combinando 51 e 50.
- Transição vertical entre a curva 51 e o patamar da função 50.
- Linha e marcador da corrente injetada sobre a curva resultante.
- Resultado textual com corrente, função responsável e tempo esperado.
- Funcionamento totalmente offline.
- Interface responsiva para desktop e celular.

### 3.2 Fora do escopo inicial

- Banco de dados local.
- Cadastro e histórico de projetos.
- Contas de usuário ou sincronização.
- Importação ou exportação de arquivos.
- Geração de relatórios.
- Execução das macros das planilhas de referência.
- Comunicação direta com malas ou equipamentos de ensaio.
- Função diferencial.
- Ensaio de curto.

Os dois últimos itens permanecem no roadmap e devem usar o mesmo núcleo de
cálculos desacoplado da interface.

## 4. Tecnologia escolhida

- Linguagem: Dart.
- Interface e multiplataforma: Flutter.
- Gráfico: `CustomPainter`, sem biblioteca externa na primeira versão.
- Testes: `flutter_test`.
- Plataformas-alvo: Windows e Android.

O núcleo matemático não deve depender de widgets do Flutter. Essa separação
permite testar as equações sem abrir a interface e facilita a inclusão futura das
funções diferencial e ensaio de curto.

## 5. Conceitos e unidades

### 5.1 RTC

O usuário informa os valores nominais primário e secundário do transformador de
corrente:

```text
RTC = TC primário / TC secundário
```

Exemplo:

```text
TC = 600/5 A
RTC = 120
```

### 5.2 Conversão de corrente

```text
I primário = I secundário × RTC
I secundário = I primário / RTC
```

Pickup e corrente injetada devem utilizar a mesma referência selecionada na
interface. Internamente, a primeira versão normaliza os valores para o secundário.

### 5.3 Tempo

- O gráfico apresenta tempo em segundos.
- Os campos de delay são informados em milissegundos.
- A apresentação do resultado usa milissegundos abaixo de 1 s e segundos a partir
  de 1 s.
- Para exibição logarítmica, um tempo matemático igual a zero deve ser desenhado no
  limite inferior do gráfico, sem alterar o valor textual de 0 ms.

## 6. Parametrização geral

Campos obrigatórios:

| Campo | Unidade | Valor inicial | Regra |
| --- | --- | --- | --- |
| TC primário | A | 600 | Maior que zero |
| TC secundário | A | 5 | Maior que zero |
| Referência | — | Secundário | Primário ou secundário |
| Corrente injetada | A | 8 | Maior ou igual a zero |

Ao alternar a referência entre primário e secundário, a interface deve deixar
claro em qual lado os valores estão sendo informados. Uma evolução recomendada é
converter automaticamente os valores já preenchidos para preservar a grandeza
física ao mudar a referência.

## 7. Parametrização da função 51

| Campo | Unidade | Regra |
| --- | --- | --- |
| Tipo de curva | — | Seleção em catálogo |
| Pickup 51 | A | Maior que zero |
| Dial | — | Maior ou igual a zero |
| Delay adicional | ms | Maior ou igual a zero |

O delay adicional é somado ao tempo calculado pela curva.

### 7.1 Equação geral

Para `M = I / Ipickup` e `M > 1`:

```text
t51 = (A × dial + K1) / (M^P − Q)
      + B × dial
      + K2
      + delay51
```

Se `M <= 1`, a função 51 não atua.

### 7.2 Catálogo inicial

| Código | Curva | A | P | K1 | B | Q | K2 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| IEC-SI | IEC Standard Inverse | 0,14 | 0,02 | 0 | 0 | 1 | 0 |
| IEC-VI | IEC Very Inverse | 13,5 | 1 | 0 | 0 | 1 | 0 |
| IEC-EI | IEC Extremely Inverse | 80 | 2 | 0 | 0 | 1 | 0 |
| IEC-LTI | IEC Long-Time Inverse | 120 | 1 | 0 | 0 | 1 | 0 |
| IEC-STI | IEC Short-Time Inverse | 0,05 | 0,04 | 0 | 0 | 1 | 0 |
| ANSI-MI | ANSI Moderately Inverse | 0,0515 | 0,02 | 0 | 0 | 1 | 0,114 |
| ANSI-VI | ANSI Very Inverse | 19,61 | 2 | 0 | 0 | 1 | 0,491 |
| ANSI-EI | ANSI Extremely Inverse | 28,2 | 2 | 0 | 0 | 1 | 0,1217 |

O catálogo deve ser ampliado de forma controlada a partir das referências dos
fabricantes. Cada nova curva precisa de casos de teste com valores conhecidos.

## 8. Parametrização da função 50

| Campo | Unidade | Regra |
| --- | --- | --- |
| Pickup 50 | A | Maior que zero |
| Dial | — | Sempre zero e não editável |
| Delay | ms | Maior ou igual a zero |

Regra:

```text
se I < pickup50: função 50 não atua
se I >= pickup50: t50 = delay50
```

O delay pode ser zero. Quando diferente de zero, representa o tempo intencional
ou o tempo considerado para a atuação instantânea.

## 9. Seleção da função responsável

Para a corrente avaliada:

```text
se nenhuma função estiver sensibilizada:
    resultado = não atua

caso contrário:
    tempo resultante = menor tempo válido entre t51 e t50
```

Em caso de igualdade, a função 50 tem prioridade de identificação.

Regra simplificada esperada quando o tempo do 50 é inferior ao do 51:

```text
I < pickup51        → não atua
pickup51 < I < I50  → função 51
I >= I50            → função com menor tempo, normalmente 50
```

O ponto exatamente igual ao pickup 51 não deve produzir tempo inverso, pois a
equação tende ao infinito.

## 10. Gráfico de seletividade

### 10.1 Eixos

- Eixo X: corrente em ampères, primário ou secundário conforme a referência.
- Eixo Y: tempo em segundos.
- Ambos os eixos em escala logarítmica.

### 10.2 Curva resultante

O gráfico deve:

1. Desenhar a curva inversa da função 51 acima do pickup.
2. Calcular o tempo da função 51 no pickup da função 50.
3. Desenhar uma linha vertical nesse pickup até o tempo da função 50.
4. Continuar no patamar correspondente ao delay da função 50.
5. Em qualquer ponto, representar o menor tempo válido entre as funções.

A curva pode ser gerada com aproximadamente 200 a 500 amostras distribuídas
logaritmicamente. Não é necessário reproduzir as milhares de linhas usadas pela
planilha.

### 10.3 Transição vertical

A linha vertical representa a mudança imediata do tempo resultante da função 51
para a função 50. Nesta especificação, ela não representa o dropout ou reset do
elemento após a corrente cair. Caso esse comportamento dinâmico seja necessário,
ele deverá ser especificado separadamente.

### 10.4 Corrente injetada

O gráfico deve exibir:

- Linha vertical pontilhada na corrente injetada.
- Marcador na interseção com a curva resultante, quando houver atuação.
- Corrente secundária equivalente.
- Corrente primária equivalente.
- Função responsável.
- Tempo resultante.

Se a corrente estiver abaixo de todos os pickups, a linha vertical continua
visível, mas não há marcador de atuação e o resultado é `Não atua`.

## 11. Interface

### 11.1 Desktop

- Painel de parâmetros à esquerda.
- Gráfico e cartões de resultado à direita.
- Atualização imediata ao alterar qualquer entrada válida.

### 11.2 Android

- Layout em uma coluna quando não houver largura suficiente.
- Painel de parâmetros acima do gráfico na primeira versão.
- Campos numéricos devem abrir teclado adequado.
- O gráfico deve preservar legibilidade e aceitar futura implementação de zoom e
  deslocamento por toque.

### 11.3 Resultados apresentados

- Corrente secundária.
- Corrente primária.
- Função responsável: 51, 50 ou não atua.
- Tempo resultante.

## 12. Validações

- TC primário e secundário maiores que zero.
- Pickups maiores que zero.
- Dial e delays não negativos.
- Valores com vírgula ou ponto decimal aceitos na interface.
- Entradas inválidas não devem fechar o aplicativo.
- Divisões por zero, potências inválidas e resultados não finitos não devem ser
  enviados ao gráfico.
- Uma entrada inválida deve ser sinalizada no campo e não pode entrar no
  cálculo. Na v0.1.0, entradas inválidas ainda viram zero ou valor padrão em
  silêncio; essa apresentação visual é a primeira pendência da Etapa 1.

## 13. Testes mínimos

- Corrente abaixo do pickup 51: não atua.
- Corrente entre os pickups 51 e 50: atua por 51.
- Corrente igual ao pickup 50: avalia 50 e 51 e escolhe o menor tempo.
- Corrente acima do pickup 50: normalmente atua por 50.
- Delay 51 é somado ao tempo inverso.
- Delay 50 igual a zero é preservado como 0 ms.
- Conversão primário/secundário com RTC conhecido.
- Cada curva do catálogo é comparada com pelo menos um valor de referência.
- Geração do gráfico não produz valores negativos, infinitos ou `NaN`.

## 14. Arquitetura inicial

```text
lib/
├── main.dart
├── domain/
│   ├── curve_definition.dart
│   └── protection_calculator.dart
└── ui/
    └── selectivity_chart.dart

test/
└── protection_calculator_test.dart
```

- `curve_definition.dart`: catálogo e coeficientes.
- `protection_calculator.dart`: conversões, equações e decisão 50/51.
- `selectivity_chart.dart`: desenho logarítmico e marcador.
- `main.dart`: composição da tela e captura das entradas.

O mapa atualizado, com classes e testes por área, fica em
[`code-map.md`](code-map.md).

## 15. Roadmap

### Etapa 1 — estabilizar 50/51

- Validação visual dos campos.
- Revisão dos coeficientes com as referências.
- Ampliação do catálogo de fabricantes.
- Zoom, pan e tooltip no gráfico.
- Permitir mais de um estágio 51 e 50.
- Ativar ou desativar individualmente cada estágio.
- Escolher nome e cor de cada estágio.

### Etapa 2 — diferencial

- Extrair e documentar as fórmulas das planilhas e PDFs de referência.
- Reimplementar as fórmulas no núcleo Dart, sem depender de Excel ou macros.
- Criar testes com casos conhecidos antes da interface.

### Etapa 3 — ensaio de curto

- Mapear entradas, fórmulas, limites e resultados da planilha de referência.
- Implementar o cálculo em módulo independente.
- Adicionar uma nova aba ao aplicativo.

## 16. Critérios de aceite do MVP

- Executa no Windows sem conexão com internet.
- Compila para Android a partir da mesma base.
- Recalcula o resultado ao modificar os parâmetros.
- Mostra corretamente uma atuação por 51 e uma atuação por 50.
- Desenha a transição vertical no pickup 50.
- Posiciona a corrente injetada no gráfico.
- Passa nos testes unitários do núcleo.
- Não requer banco, conta, servidor ou arquivo externo para funcionar.
