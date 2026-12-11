import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

struct WallpaperEditorView: View {
    let wallpaper: Wallpaper?
    @State private var inputImage: UIImage?
    @State private var editedImage: UIImage?
    @State private var brightness: Double = 0
    @State private var contrast: Double = 1
    @State private var saturation: Double = 1
    @State private var blur: Double = 0
    @State private var selectedFilter: String = "Nenhum"
    @State private var textOverlay: String = ""
    @State private var showTextEditor = false
    @Environment(\.dismiss) var dismiss

    private let filters = ["Nenhum", "Sepia", "Mono", "Noir", "Vivid", "Fade", "Chrome"]

    var body: some View {
        NavigationStack {
            VStack {
                // Preview
                if let img = editedImage ?? inputImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 400)
                        .cornerRadius(12)
                        .padding()
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 300)
                        .overlay(Text("Selecione uma imagem").foregroundColor(.secondary))
                        .padding()
                }

                // Filter picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(filters, id: \.self) { f in
                            Button(f) { selectedFilter = f; applyFilters() }
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background(selectedFilter == f ? Color.accentColor : Color(.systemGray5))
                                .foregroundColor(selectedFilter == f ? .white : .primary)
                                .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal)
                }

                // Adjustments
                VStack(spacing: 12) {
                    SliderRow(title: "Brilho", value: $brightness, range: -1...1)
                    SliderRow(title: "Contraste", value: $contrast, range: 0.5...2)
                    SliderRow(title: "Saturação", value: $saturation, range: 0...2)
                    SliderRow(title: "Desfoque", value: $blur, range: 0...10)
                }
                .padding()
                .onChange(of: brightness) { _ in applyFilters() }
                .onChange(of: contrast) { _ in applyFilters() }
                .onChange(of: saturation) { _ in applyFilters() }
                .onChange(of: blur) { _ in applyFilters() }

                // Text overlay
                HStack {
                    TextField("Texto sobreposto (opcional)", text: $textOverlay)
                        .textFieldStyle(.roundedBorder)
                    Button("Aplicar") { applyFilters() }
                }
                .padding(.horizontal)

                // Export
                Button {
                    exportImage()
                } label: {
                    Label("Exportar em Alta Resolução", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Editor")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    PhotosPickerButton { img in
                        inputImage = img
                        editedImage = img
                        applyFilters()
                    }
                }
            }
            .onAppear { loadImage() }
        }
    }

    private func loadImage() {
        guard let wp = wallpaper, let url = URL(string: wp.imageURL) else { return }
        Task {
            if let data = try? await URLSession.shared.data(from: url).0,
               let img = UIImage(data: data) {
                await MainActor.run {
                    inputImage = img
                    editedImage = img
                }
            }
        }
    }

    private func applyFilters() {
        guard let input = inputImage else { return }
        let ciImage = CIImage(image: input)
        var output = ciImage

        // Color adjustments
        let colorFilter = CIFilter.colorControls()
        colorFilter.inputImage = output
        colorFilter.brightness = Float(brightness)
        colorFilter.contrast = Float(contrast)
        colorFilter.saturation = Float(saturation)
        output = colorFilter.outputImage ?? output

        // Blur
        if blur > 0 {
            let blurFilter = CIFilter.gaussianBlur()
            blurFilter.inputImage = output
            blurFilter.radius = Float(blur)
            output = blurFilter.outputImage ?? output
        }

        // Preset filters
        switch selectedFilter {
        case "Sepia":
            let f = CIFilter.sepiaTone(); f.inputImage = output; f.intensity = 0.8; output = f.outputImage ?? output
        case "Mono":
            let f = CIFilter.photoEffectMono(); f.inputImage = output; output = f.outputImage ?? output
        case "Noir":
            let f = CIFilter.photoEffectNoir(); f.inputImage = output; output = f.outputImage ?? output
        case "Vivid":
            let f = CIFilter.vibrance(); f.inputImage = output; f.amount = 1.0; output = f.outputImage ?? output
        case "Fade":
            let f = CIFilter.photoEffectFade(); f.inputImage = output; output = f.outputImage ?? output
        case "Chrome":
            let f = CIFilter.photoEffectChrome(); f.inputImage = output; output = f.outputImage ?? output
        default: break
        }

        guard let output else { return }
        let context = CIContext()
        if let cgImage = context.createCGImage(output, from: output.extent) {
            var result = UIImage(cgImage: cgImage)
            // Text overlay
            if !textOverlay.isEmpty {
                result = addTextOverlay(to: result, text: textOverlay)
            }
            editedImage = result
        }
    }

    private func addTextOverlay(to image: UIImage, text: String) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: image.size)
        return renderer.image { ctx in
            image.draw(at: .zero)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: image.size.width / 15),
                .foregroundColor: UIColor.white,
                .strokeColor: UIColor.black,
                .strokeWidth: -3
            ]
            let str = NSAttributedString(string: text, attributes: attrs)
            let size = str.size()
            let rect = CGRect(x: (image.size.width - size.width)/2,
                              y: image.size.height - size.height - 40,
                              width: size.width, height: size.height)
            str.draw(in: rect)
        }
    }

    private func exportImage() {
        guard let img = editedImage else { return }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
    }
}

struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>

    var body: some View {
        HStack {
            Text(title).frame(width: 90, alignment: .leading)
            Slider(value: $value, in: range)
            Text(String(format: "%.2f", value)).font(.caption).frame(width: 40)
        }
    }
}

struct PhotosPickerButton: View {
    let onSelect: (UIImage) -> Void
    @State private var item: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $item, matching: .images) {
            Image(systemName: "photo")
        }
        .onChange(of: item) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    await MainActor.run { onSelect(img) }
                }
            }
        }
    }
}
EOF
echo done