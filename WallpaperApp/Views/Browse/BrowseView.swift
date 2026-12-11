import SwiftUI
import UIKit

struct BrowseView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = WallpaperViewModel()
    @State private var selectedWallpaper: Wallpaper?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("Buscar wallpapers...", text: $vm.searchQuery)
                }
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                .padding(.top, 8)

                // Category chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(WallpaperCategory.allCases) { cat in
                            Button {
                                vm.selectedCategory = cat
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: cat.iconName)
                                    Text(cat.rawValue)
                                }
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(vm.selectedCategory == cat ? Color.accentColor : Color(.systemGray5))
                                .foregroundColor(vm.selectedCategory == cat ? .white : .primary)
                                .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }

                // Grid
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(vm.filteredWallpapers) { wp in
                            WallpaperCardView(wallpaper: wp) { selectedWallpaper = wp }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Explorar")
            .sheet(item: $selectedWallpaper) { wp in
                WallpaperDetailView(wallpaper: wp)
            }
        }
    }
}
EOF
echo done