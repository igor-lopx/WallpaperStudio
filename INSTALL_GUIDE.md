# Wallpaper Studio — Guia de Instalação no iPhone

## Requisitos

- **Mac** com macOS 14 (Sonoma) ou superior
- **Xcode 15+** (baixar da App Store ou developer.apple.com)
- **Apple ID** (conta gratuita ou Apple Developer Program $99/ano)
- **iPhone 18 Pro Max** com iOS 17+
- **Cabo USB-C** para conexão

---

## Passo 1: Criar Projeto no Xcode

1. Abra o **Xcode** no Mac.
2. Selecione **File > New > Project**.
3. Escolha **iOS > App** e clique **Next**.
4. Configure:
   - **Product Name:** `WallpaperApp`
   - **Team:** selecione sua conta Apple
   - **Organization Identifier:** `com.wallpaperstudio`
   - **Interface:** SwiftUI
   - **Language:** Swift
   - **Minimum Deployment:** iOS 17.0
5. Clique **Next** e salve em uma pasta (ex: `~/Projects/WallpaperApp`).

---

## Passo 2: Substituir Código-Fonte

1. No Finder, navegue até a pasta do projeto Xcode.
2. **Delete** a pasta `WallpaperApp/` gerada pelo Xcode (a que contém `ContentView.swift` e `WallpaperAppApp.swift`).
3. **Copie** a pasta `WallpaperApp/` deste pacote (com todo o código) para o mesmo local.
4. No Xcode, arraste a pasta `WallpaperApp/` para o navegador de projetos.
5. Marque "Copy items if needed" e "Create groups".

---

## Passo 3: Adicionar Extensão de Widget

1. No Xcode: **File > New > Target**.
2. Escolha **Widget Extension** e clique **Next**.
3. Configure:
   - **Product Name:** `WallpaperWidgetExtension`
   - **Team:** mesma conta
   - **Include Configuration Intent:** desmarcado (não necessário)
4. Clique **Finish**.
5. **Delete** o arquivo `WallpaperWidgetExtension.swift` gerado.
6. **Copie** o arquivo `WallpaperWidgetExtension/WallpaperWidget.swift` deste pacote para a pasta da extensão.
7. Adicione ao target `WallpaperWidgetExtension`.

---

## Passo 4: Configurar Info.plist

1. Abra `WallpaperApp/Info.plist` no Xcode.
2. Adicione as chaves (ou copie o arquivo deste pacote):
   ```xml
   <key>NSPhotoLibraryUsageDescription</key>
   <string>Necessário para salvar wallpapers na galeria.</string>
   <key>NSPhotoLibraryAddUsageDescription</key>
   <string>Necessário para salvar wallpapers na galeria.</string>
   ```

---

## Passo 5: Configurar Code Signing

1. Selecione o projeto no navegador (ícone azul no topo).
2. Na aba **Signing & Capabilities**:
   - **Team:** selecione sua conta Apple
   - **Bundle Identifier:** `com.wallpaperstudio.app`
   - Marque **Automatically manage signing**
3. Repita para o target `WallpaperWidgetExtension`.

### Conta Gratuita vs Developer Program

| Recurso | Conta Gratuita | Developer Program ($99/ano) |
|---|---|---|
| Instalação em device próprio | ✅ (7 dias, depois re-assinar) | ✅ (1 ano) |
| TestFlight | ❌ | ✅ |
| App Store | ❌ | ✅ |
| Widgets em device | ✅ | ✅ |
| Live Photos | ✅ | ✅ |

---

## Passo 6: Compilar e Testar

### Simulador
1. Selecione um simulador (ex: iPhone 15 Pro Max) no topo do Xcode.
2. Pressione **Cmd + B** para build.
3. Pressione **Cmd + R** para rodar.
4. Verifique navegação, biblioteca, editor.

### Device (iPhone 18 Pro Max)
1. Conecte o iPhone via USB-C.
2. No iPhone: **Ajustes > Privacidade e Segurança > Modo de Desenvolvedor** → Ativar.
3. No Xcode, selecione o iPhone na lista de devices.
4. Pressione **Cmd + R**.
5. No iPhone: **Ajustes > Geral > VPN e Gerenciamento de Dispositivos** → confiar no desenvolvedor.

---

## Passo 7: Executar Testes

1. Pressione **Cmd + U** no Xcode.
2. Os testes em `Tests/WallpaperAppTests/WallpaperAppTests.swift` serão executados.
3. Verifique se todos passam (verde).

---

## Passo 8: Gerar IPA (Archive)

1. No Xcode: **Product > Destination > Any iOS Device (arm64)**.
2. **Product > Archive** (aguarde a compilação).
3. Na janela **Organizer**, selecione o archive.
4. Clique **Distribute App**.
5. Escolha **Ad Hoc** (para instalação direta) ou **Development**.
6. Selecione o team e clique **Next**.
7. O Xcode gerará o arquivo `.ipa`.
8. Salve em uma pasta acessível (ex: `~/Desktop/WallpaperApp.ipa`).

---

## Passo 9: Instalar IPA no iPhone

### Via Xcode (mais simples)
1. Conecte o iPhone.
2. No Xcode: **Window > Devices and Simulators**.
3. Selecione o iPhone.
4. Clique **+** em "Installed Apps".
5. Selecione o arquivo `.ipa`.
6. Aguarde a instalação.

### Via Apple Configurator 2 (Mac)
1. Baixe **Apple Configurator 2** da App Store.
2. Conecte o iPhone.
3. Arraste o `.ipa` para o device.

### Via AirDrop
1. Envie o `.ipa` para o iPhone via AirDrop.
2. Toque no arquivo e selecione "Instalar".

---

## Passo 10: Configurar Live Photos como Papel de Parede

1. Abra o app **Wallpaper Studio**.
2. Vá em **Criar > Live Photo**.
3. Selecione um vídeo da galeria.
4. Ajuste o trecho (1-5 segundos).
5. Toque **Criar Live Photo**.
6. O Live Photo será salvo na galeria.
7. No iPhone: **Ajustes > Papel de Parede > Adicionar Novo Papel de Parede**.
8. Selecione o Live Photo criado.
9. Configure para tela de bloqueio.

---

## Passo 11: Configurar Animações de Carregamento

1. Abra o app **Wallpaper Studio**.
2. Vá em **Criar > Animações**.
3. Selecione um estilo (Neon, Futurista, Energia, Minimalista).
4. Siga as instruções na tela para configurar via app **Atalhos**:
   - Abra **Atalhos** > **Automação** > **Criar Automação Pessoal**
   - Selecione **Carregador** > **Quando conectado**
   - Adicione ação **Abrir App** > selecione **Wallpaper Studio**
   - Desative **Perguntar antes de executar**

---

## Passo 12: Adicionar Widgets

1. Na tela inicial do iPhone, pressione e segure em espaço vazio.
2. Toque **+** no canto superior esquerdo.
3. Busque **Wallpaper Studio**.
4. Selecione um widget (Relógio, Bateria, Foto).
5. Escolha o tamanho e toque **Adicionar Widget**.

---

## Solução de Problemas

### "Untrusted Developer"
- Ajustes > Geral > VPN e Gerenciamento de Dispositivos > confiar no desenvolvedor.

### "App not installed"
- Verifique se o Bundle ID é único.
- Verifique se o device está registrado no Apple Developer Account (para Ad Hoc).

### "Signing failed"
- Verifique se a conta Apple está logada no Xcode (Settings > Accounts).
- Verifique se o Bundle ID não está em uso.

### Live Photo não aparece como papel de parede
- Certifique-se de que o Live Photo foi salvo na galeria.
- Vá em Ajustes > Papel de Parede > o Live Photo deve aparecer na seção "Live Photos".

---

## Caminhos Importantes

- **Projeto Xcode:** `~/Projects/WallpaperApp/` (após copiar)
- **IPA gerado:** `~/Desktop/WallpaperApp.ipa` (após archive)
- **Código-fonte (este pacote):** `C:\Users\Igor\Desktop\claudio\WallpaperStudio_FINAL\`
EOF
echo done