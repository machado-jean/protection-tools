# Protection Tools

Primeira versão da calculadora de curvas de sobrecorrente 50/51 para Windows e Android.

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

Instale o Flutter SDK com suporte a Windows. Na raiz do projeto, execute:

```powershell
flutter create --platforms=windows,android .
flutter pub get
flutter run -d windows
```

Para executar os testes:

```powershell
flutter test
```

## Documentação

- [Especificação funcional e técnica](docs/ESPECIFICACAO.md)
- [Instalação do ambiente Flutter](docs/INSTALACAO.md)
