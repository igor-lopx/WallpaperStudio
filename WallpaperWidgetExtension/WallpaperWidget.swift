import WidgetKit
import SwiftUI

// MARK: - Widget Entry
struct WallpaperWidgetEntry: TimelineEntry {
    let date: Date
    let wallpaperURL: String?
    let title: String
}

// MARK: - Provider
struct WallpaperProvider: TimelineProvider {
    func placeholder(in context: Context) -> WallpaperWidgetEntry {
        WallpaperWidgetEntry(date: Date(), wallpaperURL: nil, title: "Wallpaper")
    }

    func getSnapshot(in context: Context, completion: @escaping (WallpaperWidgetEntry) -> Void) {
        completion(WallpaperWidgetEntry(date: Date(), wallpaperURL: nil, title: "Wallpaper"))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WallpaperWidgetEntry>) -> Void) {
        let entry = WallpaperWidgetEntry(date: Date(), wallpaperURL: nil, title: "Wallpaper Studio")
        let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(3600)))
        completion(timeline)
    }
}

// MARK: - Clock Widget
struct ClockWidgetView: View {
    var entry: WallpaperWidgetEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
            VStack {
                Text(Date(), style: .time)
                    .font(.system(size: family == .systemSmall ? 28 : 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(Date(), style: .date)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
}

// MARK: - Battery Widget
struct BatteryWidgetView: View {
    var entry: WallpaperWidgetEntry
    var body: some View {
        ZStack {
            Color(.systemGray6)
            VStack {
                Image(systemName: "battery.75")
                    .font(.largeTitle)
                    .foregroundColor(.green)
                Text("75%")
                    .font(.headline)
            }
        }
    }
}

// MARK: - Photo Widget
struct PhotoWidgetView: View {
    var entry: WallpaperWidgetEntry
    var body: some View {
        ZStack {
            if let urlStr = entry.wallpaperURL, let url = URL(string: urlStr) {
                AsyncImage(url: url) { img in
                    img.resizable().scaledToFill()
                } placeholder: { Color.gray }
            } else {
                Color.purple.opacity(0.3)
                Image(systemName: "photo.fill").font(.largeTitle).foregroundColor(.white)
            }
        }
    }
}

// MARK: - Widget Definitions
struct ClockWidget: Widget {
    let kind = "ClockWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WallpaperProvider()) { entry in
            ClockWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Relógio")
        .description("Widget de relógio elegante.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct BatteryWidget: Widget {
    let kind = "BatteryWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WallpaperProvider()) { entry in
            BatteryWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Bateria")
        .description("Indicador de bateria.")
        .supportedFamilies([.systemSmall])
    }
}

struct PhotoWidget: Widget {
    let kind = "PhotoWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WallpaperProvider()) { entry in
            PhotoWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Foto")
        .description("Exibe wallpapers favoritos.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct WallpaperWidgetBundle: WidgetBundle {
    var body: some Widget {
        ClockWidget()
        BatteryWidget()
        PhotoWidget()
    }
}
EOF
echo done