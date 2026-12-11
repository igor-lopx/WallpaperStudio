import SwiftUI
import UIKit

struct WallpaperCardView: View {
    let wallpaper: Wallpaper
    let onTap: () -> Void
    @EnvironmentObject var appState: AppState

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                AsyncImage(url: URL(string: wallpaper.thumbnailURL)) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure:
                        Color.gray.opacity(0.3)
                    case .empty:
                        ProgressView()
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 160, height: 280)
                .clipped()
                .cornerRadius(16)

                LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .top, endPoint: .bottom)
                    .cornerRadius(16)

                VStack(alignment: .leading, spacing: 4) {
                    Text(wallpaper.title)
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .lineLimit(1)
                    HStack(spacing: 4) {
                        Image(systemName: wallpaper.category.iconName)
                            .font(.caption2)
                        Text(wallpaper.category.rawValue)
                            .font(.caption2)
                    }
                    .foregroundColor(.white.opacity(0.8))
                }
                .padding(8)

                if appState.isFavorite(wallpaper.id) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                        .padding(8)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                }
            }
            .frame(width: 160, height: 280)
        }
        .buttonStyle(.plain)
    }
}

struct WallpaperDetailView: View {
    let wallpaper: Wallpaper
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var showEditor = false
    @State private var savedMessage = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                AsyncImage(url: URL(string: wallpaper.imageURL)) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFit()
                    } else if phase.error != nil {
                        Color.gray
                    } else {
                        ProgressView().tint(.white)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.white)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            appState.toggleFavorite(wallpaper.id)
                        } label: {
                            Image(systemName: appState.isFavorite(wallpaper.id) ? "heart.fill" : "heart")
                                .foregroundColor(appState.isFavorite(wallpaper.id) ? .red : .white)
                        }
                        Button {
                            saveToPhotos()
                        } label: {
                            Image(systemName: "arrow.down.circle").foregroundColor(.white)
                        }
                        Button {
                            showEditor = true
                        } label: {
                            Image(systemName: "slider.horizontal.3").foregroundColor(.white)
                        }
                    }
                }
            }
            .sheet(isPresented: $showEditor) {
                WallpaperEditorView(wallpaper: wallpaper)
            }
            .overlay(alignment: .bottom) {
                if savedMessage {
                    Text("Salvo na galeria!")
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                        .padding(.bottom, 40)
                }
            }
            .onAppear { appState.recordView(wallpaper.id) }
        }
    }

    private func saveToPhotos() {
        guard let url = URL(string: wallpaper.imageURL) else { return }
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if let img = UIImage(data: data) {
                    UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
                    appState.recordDownload(wallpaper.id)
                    savedMessage = true
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                    savedMessage = false
                }
            } catch {
                print("Save error: \(error)")
            }
        }
    }
}
EOF
echo done