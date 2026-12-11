import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = HomeViewModel()
    @StateObject private var service = WallpaperService()
    @State private var selectedWallpaper: Wallpaper?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Wallpaper Studio")
                                .font(.largeTitle.bold())
                            Text("Personalize seu iPhone")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .foregroundColor(.accentColor)
                    }
                    .padding(.horizontal)

                    // Featured Collections
                    if !vm.collections.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Coleções em Destaque")
                                .font(.title3.bold())
                                .padding(.horizontal)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(vm.collections) { col in
                                        CollectionCard(collection: col)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }

                    // Featured Wallpapers
                    section(title: "Destaques", items: vm.featured)

                    // Popular
                    section(title: "Mais Populares", items: vm.popular)

                    // New Arrivals
                    section(title: "Novidades", items: vm.newArrivals)

                    // Recommendations
                    if !vm.recommendations.isEmpty {
                        section(title: "Recomendados para Você", items: vm.recommendations)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .refreshable { await vm.load(from: service, appState: appState) }
            .onAppear { vm.load(from: service, appState: appState) }
            .sheet(item: $selectedWallpaper) { wp in
                WallpaperDetailView(wallpaper: wp)
            }
        }
    }

    @ViewBuilder
    private func section(title: String, items: [Wallpaper]) -> some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text(title).font(.title3.bold()).padding(.horizontal)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(items) { wp in
                            WallpaperCardView(wallpaper: wp) { selectedWallpaper = wp }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

struct CollectionCard: View {
    let collection: WallpaperCollection
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: URL(string: collection.coverImageURL)) { phase in
                if let img = phase.image {
                    img.resizable().scaledToFill()
                } else {
                    Color.gray.opacity(0.3)
                }
            }
            .frame(width: 260, height: 140)
            .clipped()
            LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 2) {
                Text(collection.title).font(.headline).foregroundColor(.white)
                Text(collection.subtitle).font(.caption).foregroundColor(.white.opacity(0.8))
            }
            .padding(12)
        }
        .frame(width: 260, height: 140)
        .cornerRadius(16)
    }
}
EOF
echo done