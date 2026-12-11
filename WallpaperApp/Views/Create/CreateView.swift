import SwiftUI
import UIKit
import PhotosUI

struct CreateView: View {
    @State private var showLivePhotoCreator = false
    @State private var showEditor = false
    @State private var showChargingAnimations = false
    @State private var selectedImage: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Criar")
                        .font(.largeTitle.bold())
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                    // Quick actions
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ActionCard(title: "Live Photo", subtitle: "Converter vídeo em Live Photo", icon: "livephoto", color: .cyan) {
                            showLivePhotoCreator = true
                        }
                        ActionCard(title: "Editor", subtitle: "Editar wallpaper", icon: "slider.horizontal.3", color: .purple) {
                            showEditor = true
                        }
                        ActionCard(title: "Animações", subtitle: "Carregamento neon/futurista", icon: "bolt.fill", color: .orange) {
                            showChargingAnimations = true
                        }
                        ActionCard(title: "Temas", subtitle: "Pacotes de temas", icon: "paintpalette.fill", color: .pink) {
                        }
                    }
                    .padding(.horizontal)

                    // Import from photos
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Importar da Galeria")
                            .font(.title3.bold())
                            .padding(.horizontal)
                        PhotosPicker(selection: $selectedImage, matching: .images) {
                            HStack {
                                Image(systemName: "photo.on.rectangle.angled")
                                Text("Selecionar imagem")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .sheet(isPresented: $showLivePhotoCreator) { LivePhotoCreatorView() }
            .sheet(isPresented: $showEditor) { WallpaperEditorView(wallpaper: nil) }
            .sheet(isPresented: $showChargingAnimations) { ChargingAnimationsView() }
        }
    }
}

struct ActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                Text(title).font(.headline)
                Text(subtitle).font(.caption).foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}
EOF
echo done