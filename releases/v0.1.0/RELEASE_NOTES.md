# Protection Tools v0.1.0

Primeira versão de teste da calculadora de curvas de sobrecorrente 50/51.

## Conteúdo

- configuração da relação do transformador de corrente;
- entradas referidas ao primário ou ao secundário;
- curvas IEC e ANSI para a função 51;
- pickup, dial e delay adicional da função 51;
- pickup e delay da função 50;
- gráfico logarítmico da curva resultante 50/51;
- indicação da corrente injetada, função responsável e tempo esperado;
- pacotes para Windows x64 e Android.

## Instalação

### Windows

Extraia todo o arquivo ZIP para uma pasta e execute `protection_tools.exe`. O
executável depende das DLLs e da pasta `data` incluídas no mesmo pacote.

### Android

Transfira o APK para o dispositivo e autorize a instalação de aplicativos dessa
origem quando solicitado.

## Limitações

- versão destinada a avaliação interna;
- APK assinado com chave de depuração, inadequado para publicação em loja;
- identificador Android provisório `com.example.protection_tools`;
- não inclui instalador do Windows;
- validação visual de campos, zoom, pan e tooltip ainda estão no roadmap.

## Validação

- `flutter analyze`: sem problemas;
- `flutter test`: 4 testes aprovados;
- build Windows x64 em modo release concluído;
- build APK Android em modo release concluído.
