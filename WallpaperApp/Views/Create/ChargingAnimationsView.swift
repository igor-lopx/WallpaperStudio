import SwiftUI

struct ChargingAnimationsView: View {
    @State private var selectedStyle = "Neon"
    let styles = ["Neon", "Futurista", "Energia", "Minimalista"]
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Animações de Carregamento")
                    .font(.largeTitle.bold())

                Text("Selecione um estilo de animação para quando o iPhone for conectado ao carregador.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                // Preview
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.black)
                        .frame(height: 200)
                    ChargingAnimationPreview(style: selectedStyle)
                }
                .padding(.horizontal)

                // Style picker
                HStack(spacing: 12) {
                    ForEach(styles, id: \.self) { style in
                        Button(style) { selectedStyle = style }
                            .padding(.horizontal, 16).padding(.vertical, 8)
                            .background(selectedStyle == style ? Color.accentColor : Color(.systemGray5))
                            .foregroundColor(selectedStyle == style ? .white : .primary)
                            .cornerRadius(20)
                    }
                }

                // Battery indicator
                VStack(spacing: 8) {
                    Text("Indicador de Bateria")
                        .font(.headline)
                    BatteryIndicator(level: 0.75)
                }
                .padding()

                // Instructions for Shortcuts
                VStack(alignment: .leading, spacing: 12) {
                    Text("Como configurar no iOS")
                        .font(.title3.bold())
                    Text("1. Abra o app Atalhos\n2. Vá em Automação > Criar Automação Pessoal\n3. Selecione 'Carregador' > 'Quando conectado'\n4. Adicione a ação 'Mostrar Notificação' ou 'Abrir App'\n5. Selecione este app e a animação desejada\n6. Desative 'Perguntar antes de executar'")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Fechar") { dismiss() } }
            }
        }
    }
}

struct ChargingAnimationPreview: View {
    let style: String
    @State private var animate = false

    var body: some View {
        ZStack {
            switch style {
            case "Neon":
                Circle()
                    .stroke(LinearGradient(colors: [.cyan, .purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 4)
                    .frame(width: 80, height: 80)
                    .scaleEffect(animate ? 1.2 : 0.9)
                    .opacity(animate ? 1 : 0.6)
            case "Futurista":
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing))
                    .frame(width: animate ? 120 : 40, height: 8)
            case "Energia":
                Image(systemName: "bolt.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.yellow)
                    .scaleEffect(animate ? 1.3 : 1.0)
                    .opacity(animate ? 1 : 0.7)
            default:
                Circle()
                    .fill(Color.white.opacity(0.8))
                    .frame(width: 20, height: 20)
                    .scaleEffect(animate ? 1.5 : 1.0)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

struct BatteryIndicator: View {
    let level: Double
    var body: some View {
        HStack(spacing: 4) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.gray, lineWidth: 2)
                    .frame(width: 60, height: 24)
                RoundedRectangle(cornerRadius: 2)
                    .fill(level > 0.2 ? Color.green : Color.red)
                    .frame(width: 54 * level, height: 18)
                    .padding(.leading, 3)
            }
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.gray)
                .frame(width: 4, height: 10)
            Text("\(Int(level * 100))%")
                .font(.caption)
        }
    }
}
EOF
echo done