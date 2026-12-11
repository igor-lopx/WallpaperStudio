import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @State private var showThemePicker = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.accentColor)
                        VStack(alignment: .leading) {
                            Text("Meu Perfil")
                                .font(.title2.bold())
                            Text("Wallpaper Studio Premium")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }

                Section("Estatísticas") {
                    LabeledContent("Favoritos", value: "\(appState.favoriteIDs.count)")
                    LabeledContent("Visualizados", value: "\(appState.viewHistory.count)")
                    LabeledContent("Downloads", value: "\(appState.downloadHistory.count)")
                }

                Section("Aparência") {
                    Picker("Tema", selection: $appState.currentTheme) {
                        ForEach(AppTheme.allCases, id: \.self) { t in
                            Text(t.rawValue.capitalized).tag(t)
                        }
                    }
                    .onChange(of: appState.currentTheme) { new in
                        appState.preferredColorScheme = new.colorScheme
                    }
                }

                Section("Cache") {
                    Button("Limpar cache de imagens") {
                        ImageCacheService.shared.clearCache()
                    }
                }

                Section("Sobre") {
                    LabeledContent("Versão", value: "1.0.0")
                    LabeledContent("Plataforma", value: "iOS 17+")
                    Text("Desenvolvido com SwiftUI, PhotoKit, WidgetKit e Core Image.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Perfil")
        }
    }
}
EOF
echo done