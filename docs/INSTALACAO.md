# Instalação do ambiente Flutter

Este guia prepara um computador Windows para desenvolver, testar e compilar o
Protection Tools para Windows e Android.

Seções: 1 O que será instalado · 2 Git · 3 Flutter SDK · 4 Windows ·
5 Android · 6 Testar no Android · 7 Preparar este projeto · 8 Validar o
código · 9 e 10 Executar · 11 e 12 Gerar pacotes · 13 Diagnóstico ·
14 Checklist final. Leia só a seção necessária.

As páginas oficiais devem prevalecer caso algum nome de componente ou versão
mude:

- [Instalação do Flutter](https://docs.flutter.dev/install)
- [Configuração para Windows](https://docs.flutter.dev/platform-integration/windows/setup)
- [Configuração para Android](https://docs.flutter.dev/platform-integration/android/setup)
- [Android Studio](https://developer.android.com/studio)
- [Visual Studio](https://visualstudio.microsoft.com/downloads/)

## 1. O que será instalado

| Componente | Finalidade | Obrigatório |
| --- | --- | --- |
| Git for Windows | Obter e versionar código | Sim |
| Flutter SDK | Flutter e Dart | Sim |
| VS Code | Editor recomendado | Não, mas recomendado |
| Extensões Flutter e Dart | Desenvolvimento no VS Code | Recomendado |
| Visual Studio | Compilar o aplicativo Windows | Para Windows |
| Desktop development with C++ | Toolchain nativa do Windows | Para Windows |
| Android Studio | Android SDK, emulador e ferramentas | Para Android |
| Dispositivo ou emulador | Executar a versão Android | Para testar Android |

Visual Studio e Visual Studio Code são produtos diferentes. O VS Code é o
editor; o Visual Studio fornece o compilador nativo necessário para Windows.

## 2. Instalar o Git

1. Baixe o Git em <https://git-scm.com/download/win>.
2. Execute o instalador mantendo as opções padrão, salvo preferência pessoal.
3. Abra um novo PowerShell e verifique:

```powershell
git --version
```

Se o comando já funcionar, não é necessário reinstalar.

## 3. Instalar o Flutter SDK

### Opção recomendada: pelo VS Code

1. Instale o [VS Code](https://code.visualstudio.com/).
2. Instale a extensão `Flutter` publicada pela Dart Code.
3. Abra a paleta com `Ctrl+Shift+P`.
4. Execute `Flutter: New Project`.
5. Quando solicitado, escolha `Download SDK`.
6. Selecione uma pasta sem espaços, caracteres especiais ou necessidade de
   administrador, por exemplo:

```text
C:\Users\SEU_USUARIO\develop\flutter
```

7. Permita que a extensão adicione o Flutter ao `PATH`.
8. Feche e abra novamente o VS Code e o PowerShell.

### Opção manual

1. Baixe o pacote estável na página oficial:
   <https://docs.flutter.dev/install/manual>.
2. Extraia para uma pasta como:

```text
C:\Users\SEU_USUARIO\develop\flutter
```

3. Não instale dentro de `C:\Program Files`, porque essa pasta costuma exigir
   privilégios administrativos.
4. Adicione ao `Path` do usuário:

```text
C:\Users\SEU_USUARIO\develop\flutter\bin
```

5. Feche e abra novamente os terminais.

### Verificação

```powershell
flutter --version
dart --version
flutter doctor -v
```

É normal o `flutter doctor` apontar pendências de Android e Visual Studio antes
das próximas etapas.

## 4. Preparar a compilação para Windows

1. Baixe o Visual Studio Community pela página oficial.
2. No Visual Studio Installer, selecione a carga de trabalho:

```text
Desktop development with C++
```

3. Mantenha instalados os componentes padrão dessa carga, incluindo o MSVC e o
   Windows SDK.
4. Conclua a instalação e reinicie o terminal.
5. Verifique:

```powershell
flutter doctor -v
flutter devices
```

O resultado deve apresentar uma ferramenta Windows disponível. Se o Visual
Studio já estiver instalado, abra o Visual Studio Installer, escolha `Modify` e
adicione a carga de trabalho.

## 5. Preparar a compilação para Android

### 5.1 Instalar o Android Studio

1. Baixe e instale a versão estável mais recente do Android Studio.
2. Abra o programa e conclua o assistente inicial.
3. Na tela inicial, acesse `More Actions > SDK Manager`. Com um projeto aberto,
   use `Tools > SDK Manager`.

### 5.2 Instalar SDK e ferramentas

Na aba `SDK Platforms`, instale a plataforma Android recomendada pela documentação
atual do Flutter.

Na aba `SDK Tools`, confirme a instalação de:

- Android SDK Build-Tools.
- Android SDK Command-line Tools.
- Android Emulator.
- Android SDK Platform-Tools.
- CMake.
- NDK (Side by side).

O NDK e o CMake podem parecer desnecessários para um aplicativo Dart simples,
mas fazem parte do conjunto atualmente recomendado pelo Flutter para Android.

### 5.3 Aceitar licenças

Abra o PowerShell:

```powershell
flutter doctor --android-licenses
```

Leia e aceite as licenças necessárias. Depois execute:

```powershell
flutter doctor -v
```

As seções `Android toolchain` e `Android Studio` não devem conter erros.

## 6. Escolher como testar no Android

### Opção A: aparelho físico

1. No aparelho, habilite as opções do desenvolvedor.
2. Ative `Depuração USB` ou `Depuração sem fio`.
3. No Windows, instale o driver USB do fabricante se necessário.
4. Conecte o aparelho e autorize o computador.
5. Verifique:

```powershell
flutter devices
```

### Opção B: emulador

1. No Android Studio, abra `Tools > Device Manager`.
2. Clique em `Create Virtual Device`.
3. Escolha um telefone.
4. Baixe uma imagem Android compatível com o processador do computador.
5. Ative aceleração gráfica por hardware nas opções do dispositivo.
6. Inicie o emulador.
7. Verifique:

```powershell
flutter emulators
flutter devices
```

Um aparelho físico costuma consumir menos recursos do computador que o emulador.

## 7. Preparar este projeto

Abra um PowerShell na raiz do repositório:

```powershell
Set-Location -LiteralPath C:\caminho\para\protection-tools
flutter pub get
```

Os diretórios nativos `windows` e `android` já fazem parte do repositório
desde a v0.1.0. Só se algum deles faltar, gere-o com
`flutter create --platforms=windows,android .` e confira o diff antes de
versionar.

## 8. Validar o código

Execute:

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

O desenvolvimento deve avançar somente depois de resolver erros de análise e
testes. Avisos podem ser avaliados individualmente, mas não devem ser ignorados em
bloco.

## 9. Executar no Windows

Liste os dispositivos:

```powershell
flutter devices
```

Execute:

```powershell
flutter run -d windows
```

Durante a execução:

- `r` aplica hot reload.
- `R` reinicia o aplicativo.
- `q` encerra.

## 10. Executar no Android

Com um aparelho ou emulador disponível:

```powershell
flutter devices
flutter run -d ID_DO_DISPOSITIVO
```

Se houver somente um dispositivo Android conectado, normalmente basta:

```powershell
flutter run
```

## 11. Gerar executável Windows

```powershell
flutter build windows --release
```

A saída fica normalmente em:

```text
build\windows\x64\runner\Release\
```

Essa pasta contém o executável e as bibliotecas necessárias. Um instalador pode
ser criado futuramente, mas está fora do MVP.

## 12. Gerar APK Android para teste

```powershell
flutter build apk --release
```

O APK fica normalmente em:

```text
build\app\outputs\flutter-apk\app-release.apk
```

Para instalar em um dispositivo conectado:

```powershell
flutter install
```

Para publicação na Play Store, deve-se gerar um Android App Bundle e configurar
assinatura própria:

```powershell
flutter build appbundle --release
```

A assinatura e a publicação serão documentadas quando houver intenção de
distribuir o aplicativo.

## 13. Diagnóstico rápido

### `flutter` não é reconhecido

- Confirme que `flutter\bin` está no `Path` do usuário.
- Feche e abra o terminal.
- Execute `where.exe flutter`.

### Visual Studio não é detectado

- Confirme que instalou o Visual Studio completo, não somente o VS Code.
- Adicione `Desktop development with C++` pelo Visual Studio Installer.
- Execute `flutter doctor -v` novamente.

### Android licenses not accepted

```powershell
flutter doctor --android-licenses
```

### Android SDK não é encontrado

- Abra o SDK Manager e confirme que o SDK foi instalado.
- Execute `flutter doctor -v` para obter o caminho e a pendência exatos.
- Evite configurar variáveis manualmente antes de verificar o diagnóstico.

### Nenhum aparelho aparece

```powershell
flutter devices
adb devices
```

- Confirme a autorização exibida no telefone.
- Teste outro cabo USB com suporte a dados.
- Instale o driver OEM quando necessário.

## 14. Checklist final

O computador está pronto quando:

- `flutter --version` funciona.
- `dart --version` funciona.
- `flutter doctor -v` aprova Flutter, Android e Windows.
- `flutter devices` mostra Windows e pelo menos um destino Android.
- `flutter analyze` termina sem erros.
- `flutter test` passa.
- `flutter run -d windows` abre o aplicativo.
- `flutter run` abre o aplicativo em um dispositivo Android.
