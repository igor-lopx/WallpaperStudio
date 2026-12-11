# Wallpaper Studio — App Premium de Wallpapers para iOS

App iOS nativo em SwiftUI para personalização de iPhone (wallpapers estáticos, animados, Live Photos, editor, widgets, animações de carregamento).

## Requisitos
- macOS 14+ com Xcode 15+
- iOS 17+ (target iPhone 18 Pro Max)
- Swift 5.9+

## Estrutura do Projeto
```
WallpaperApp/
├── WallpaperApp/          # Código-fonte principal
│   ├── App/               # Entry point + AppState
│   ├── Models/            # Wallpaper, Category, Collection, Theme
│   ├── Services/          # WallpaperService, ImageCacheService
│   ├── ViewModels/        # MVVM view models
│   ├── Views/             # 5 abas + componentes
│   │   ├── Home/
│   │   ├── Browse/
│   │   ├── Create/
│   │   ├── Favorites/
│   │   ├── Profile/
│   │   └── Common/
│   ├── Editor/            # Editor com Core Image
│   ├── LiveWallpapers/    # Criador de Live Photos (AVFoundation + PhotoKit)
│   ├── Widgets/           # (referência) WidgetKit
│   └── Resources/         # Assets, catalog.json
├── WallpaperWidgetExtension/  # Extensão de widgets (WidgetKit)
├── Tests/                 # Testes unitários e UI
└── Package.swift          # Swift Package Manager
```

## Como Compilar no Xcode

1. Abra o Xcode e crie um novo projeto: **File > New > Project > iOS > App**
   - Nome: `WallpaperApp`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum Deployment: iOS 17.0

2. Substitua a pasta `WallpaperApp/` do projeto criado pelo conteúdo desta pasta.

3. Adicione a extensão de Widget:
   - File > New > Target > Widget Extension
   - Nome: `WallpaperWidgetExtension`
   - Copie o arquivo `WallpaperWidget.swift` para a extensão.

4. Configure permissões no `Info.plist`:
   ```xml
   <key>NSPhotoLibraryUsageDescription</key>
   <string>Necessário para salvar wallpapers na galeria.</string>
   <key>NSPhotoLibraryAddUsageDescription</key>
   <string>Necessário para salvar wallpapers na galeria.</string>
   ```

5. Build: `Cmd + B` e Run: `Cmd + R` em simulador ou device.

## Instalação no iPhone 18 Pro Max

1. Conecte o iPhone via USB.
2. Selecione o device no Xcode.
3. Configure signing: Xcode > Settings > Accounts > adicione Apple ID.
4. Selecione o team de desenvolvimento.
5. Build & Run (`Cmd + R`).
6. No iPhone: Ajustes > Geral > VPN e Gerenciamento de Dispositivos > confiar no desenvolvedor.

## Funcionalidades Implementadas

### A. Biblioteca de Wallpapers
- 40+ wallpapers seed com imagens reais do Unsplash
- 12 categorias (Natureza, Carros, Tecnologia, Anime, Espaço, Abstratos, Minimalistas, Cinematográficos, AMOLED, Live, Animados)
- Busca por palavras-chave
- Favoritos com persistência UserDefaults
- Histórico de visualização
- Preview em tela cheia
- Download e salvamento na galeria (PhotoKit)
- Cache inteligente (NSCache + disco)
- Sistema de recomendações baseado em favoritos

### B. Live Wallpapers
- Seleção de vídeo da galeria (PhotosPicker)
- Preview do vídeo (AVPlayer)
- Seleção de trecho (início + duração, 1-5s)
- Exportação como Live Photo via PHAssetCreationRequest + AVAssetExportSession
- Compatível com recursos de papel de parede do iOS

### C. Editor de Wallpapers
- Core Image: brilho, contraste, saturação, desfoque
- 7 filtros (Sepia, Mono, Noir, Vivid, Fade, Chrome)
- Sobreposição de texto
- Exportação em alta resolução (UIImageWriteToSavedPhotosAlbum)

### D. Animações de Carregamento
- 4 estilos (Neon, Futurista, Energia, Minimalista)
- Indicador de bateria
- Instruções para configurar via app Atalhos (automação de carregador)

### E. Widgets (WidgetKit)
- Relógio (pequeno/médio/grande)
- Bateria
- Foto (pequeno/médio/grande)

### F. Personalização
- Temas (sistema/claro/escuro)
- Coleções de wallpapers
- Favoritos

## Limitações Técnicas do iOS

1. **Live Photos**: Criados via PHAssetCreationRequest com recurso pairedVideo. O iOS não permite definir Live Photo como papel de parede diretamente via API pública — o usuário deve ir em Ajustes > Papel de Parede.
2. **Ícones personalizados**: Requerem atalhos manuais do usuário (Shortcuts app).
3. **Animações de carregamento**: Requerem automação via app Atalhos (não há API para interceptar evento de carregamento).
4. **Wallpapers animados**: iOS não suporta wallpapers animados de terceiros na tela de bloqueio além de Live Photos.
5. **Widget de bateria**: Requer entitlements especiais para dados reais de bateria em widgets.
6. **Background fetch de catálogo**: Limitado pelo sistema.

## Fontes de Imagens
- Unsplash (licença gratuita para uso comercial)
- Pexels (licença gratuita)
- Estrutura preparada para catálogo remoto (GitHub raw / CDN)

## Testes
- Testes unitários: Models, Services, ViewModels
- Testes de UI: Navegação, fluxos de salvamento
- Executar: `Cmd + U` no Xcode
EOF
echo done