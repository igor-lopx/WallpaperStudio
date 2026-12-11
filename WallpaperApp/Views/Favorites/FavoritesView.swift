import SwiftUI
import UIKit

struct FavoritesView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = FavoritesViewModel()
    @State private var selectedWallpaper: Wallpaper?

    var body: some View {
        NavigationStack {
            Group {
                if vm.favorites.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        Text("Nenhum favorito ainda")
                            .font(.title3)
                        Text("Toque no coração em qualquer wallpaper para salvá-lo aqui.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(vm.favorites) { wp in
                                WallpaperCardView(wallpaper: wp) { selectedWallpaper = wp }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Favoritos")
            .onAppear { vm.bind(appState: appState) }
            .onChange(of: appState.favoriteIDs) { _ in vm.rebuild() }
            .sheet(item: $selectedWallpaper) { wp in WallpaperDetailView(wallpaper: wp) }
        }
    }
}
EOF
echo done