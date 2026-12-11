import SwiftUI
import Photos
import PhotosUI
import AVFoundation

struct LivePhotoCreatorView: View {
    @State private var selectedVideo: PhotosPickerItem?
    @State private var videoURL: URL?
    @State private var isProcessing = false
    @State private var statusMessage = ""
    @State private var startTime: Double = 0
    @State private var duration: Double = 3
    @State private var videoDuration: Double = 0
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Criar Live Photo")
                    .font(.largeTitle.bold())

                PhotosPicker(selection: $selectedVideo, matching: .videos) {
                    Label("Selecionar vídeo da galeria", systemImage: "video.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .onChange(of: selectedVideo) { item in loadVideo(item) }

                if let url = videoURL {
                    VideoPreview(url: url)
                        .frame(height: 300)
                        .cornerRadius(12)
                        .padding(.horizontal)

                    VStack(spacing: 8) {
                        Text("Trecho selecionado: \(String(format: "%.1f", startTime))s - \(String(format: "%.1f", startTime + duration))s")
                            .font(.caption)
                        Slider(value: $startTime, in: 0...(max(0, videoDuration - duration)))
                        HStack {
                            Text("Duração: \(String(format: "%.1f", duration))s")
                            Slider(value: $duration, in: 1...min(5, videoDuration))
                        }
                    }
                    .padding(.horizontal)

                    Button {
                        createLivePhoto()
                    } label: {
                        if isProcessing {
                            ProgressView().tint(.white)
                        } else {
                            Label("Exportar como Live Photo", systemImage: "livephoto")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .disabled(isProcessing)
                }

                if !statusMessage.isEmpty {
                    Text(statusMessage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding()
                }

                Text("Nota: A criação de Live Photos utiliza as APIs públicas PHAssetCreationRequest e PHLivePhoto. O vídeo será processado e salvo na biblioteca de fotos como Live Photo.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding()
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }

    private func loadVideo(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            if let url = try? await item.loadTransferable(type: URL.self) {
                await MainActor.run {
                    videoURL = url
                    let asset = AVAsset(url: url)
                    videoDuration = CMTimeGetSeconds(asset.duration)
                    duration = min(3, videoDuration)
                }
            }
        }
    }

    private func createLivePhoto() {
        guard let url = videoURL else { return }
        isProcessing = true
        statusMessage = "Processando..."

        Task {
            do {
                // Trim video to selected range
                let asset = AVAsset(url: url)
                let composition = AVMutableComposition()
                guard let track = asset.tracks(withMediaType: .video).first else { throw NSError(domain: "NoVideo", code: 1) }
                let compTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)
                let start = CMTime(seconds: startTime, preferredTimescale: 600)
                let dur = CMTime(seconds: duration, preferredTimescale: 600)
                try compTrack?.insertTimeRange(CMTimeRange(start: start, duration: dur), of: track, at: .zero)

                // Export trimmed video
                let exportURL = FileManager.default.temporaryDirectory.appendingPathComponent("trimmed.mov")
                if FileManager.default.fileExists(atPath: exportURL.path) {
                    try FileManager.default.removeItem(at: exportURL)
                }
                guard let exporter = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else { throw NSError(domain: "Export", code: 2) }
                exporter.outputURL = exportURL
                exporter.outputFileType = .mov
                await exporter.export()

                // Save as Live Photo via PHAssetCreationRequest
                try await PHPhotoLibrary.shared().performChanges {
                    let creationRequest = PHAssetCreationRequest.forAsset()
                    creationRequest.addResource(with: .pairedVideo, fileURL: exportURL, options: nil)
                }
                await MainActor.run {
                    statusMessage = "Live Photo salva na galeria com sucesso!"
                    isProcessing = false
                }
            } catch {
                await MainActor.run {
                    statusMessage = "Erro: \(error.localizedDescription)"
                    isProcessing = false
                }
            }
        }
    }
}

struct VideoPreview: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let vc = AVPlayerViewController()
        vc.player = AVPlayer(url: url)
        vc.player?.play()
        return vc
    }
    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {}
}
EOF
echo done