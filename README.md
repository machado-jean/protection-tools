# Protection Tools

Ferramentas offline para apoiar cálculos, análises e ensaios de proteção
elétrica, no Windows e no Android. A primeira é a calculadora de curvas de
sobrecorrente 50/51.

## Estado

A v0.1.0 é uma versão de avaliação interna: cálculo 50/51, gráfico de
seletividade, builds Windows x64 e Android, quatro testes e análise estática
sem problemas
([notas da versão](releases/v0.1.0/RELEASE_NOTES.md)). O APK usa
identificador e assinatura provisórios e não está pronto para loja.

## Funcionalidades

- RTC com valores primário e secundário.
- Entradas em corrente primária ou secundária.
- Curvas IEC e ANSI para a função 51.
- Pickup, dial e delay adicional da função 51.
- Pickup e delay da função instantânea 50.
- Curva resultante 50/51 em escala logarítmica.
- Transição vertical entre 51 e 50.
- Marcação da corrente injetada e indicação da função responsável.

## Executar

Com o ambiente pronto ([instalação](docs/INSTALACAO.md)), na raiz do
projeto:

```powershell
flutter pub get
flutter run -d windows
```

Gates de qualidade, os mesmos exigidos antes de um Pull Request:

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Como contribuir

O desenvolvimento usa o Claude Code. As instruções de trabalho, o ciclo PDCA
e as proibições estão em [`CLAUDE.md`](CLAUDE.md). Toda mudança entra por
branch temática e Pull Request.

A pasta `references/` (curvas de fabricantes, PDFs e planilhas) e os pacotes
de `releases/` ficam só na máquina local: são material de terceiros ou
binários e não entram no Git.

## Documentação

- [Especificação funcional e técnica](docs/ESPECIFICACAO.md)
- [Instalação do ambiente Flutter](docs/INSTALACAO.md)
- [Mapa do código](docs/code-map.md)
- [Instruções para o Claude Code](CLAUDE.md)
