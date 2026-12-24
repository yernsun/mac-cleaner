// Documentation only. Render the production view in memory with deterministic
// fictional data. Never capture a live window or run a scan for screenshots.
import SwiftUI
import AppKit
import ImageIO

@main
enum Preview {
    static func captions(_ language: Language) -> (cache: String, duplicates: String, privacy: String, sample: String) {
        switch language {
        case .english, .system:
            return ("See what’s taking up space on your Mac.", "Spot duplicate downloads. Keep the original.",
                    "Open source   ·   No ads   ·   No telemetry   ·   No background service", "DEMO DATA")
        case .simplified:
            return ("看看 Mac 空间都用在哪儿。", "核对重复下载，保留需要的那一份。",
                    "源码公开可审查   ·   无广告   ·   无遥测   ·   无常驻服务", "演示数据")
        case .traditional:
            return ("看看 Mac 的空間都用在哪裡。", "找出重複下載的檔案，保留需要的那一份。",
                    "原始碼公開可查   ·   無廣告   ·   無遙測   ·   無常駐服務", "示範資料")
        case .japanese:
            return ("Mac の容量を何が使っているか、ひと目で。", "重複するダウンロードを見つけて、必要なファイルを残す。",
                    "オープンソース   ·   広告なし   ·   テレメトリなし   ·   常駐サービスなし", "サンプルデータ")
        case .german:
            return ("Was belegt Speicherplatz auf deinem Mac?", "Doppelte Downloads finden. Das Original behalten.",
                    "Open Source   ·   Keine Werbung   ·   Keine Telemetrie   ·   Kein Hintergrunddienst", "BEISPIELDATEN")
        case .french:
            return ("Qu’est-ce qui prend de la place sur votre Mac ?", "Repérez les doublons et gardez l’original.",
                    "Code ouvert   ·   Sans publicité   ·   Sans télémétrie   ·   Sans service en arrière-plan", "DONNÉES FICTIVES")
        case .spanish:
            return ("Descubre qué ocupa espacio en tu Mac.", "Identifica las descargas duplicadas y conserva el original.",
                    "Código abierto   ·   Sin anuncios   ·   Sin telemetría   ·   Sin servicios en segundo plano", "DATOS DE EJEMPLO")
        case .portuguese:
            return ("Veja o que ocupa espaço no seu Mac.", "Encontre downloads duplicados e guarde o original.",
                    "Código aberto   ·   Sem anúncios   ·   Sem telemetria   ·   Sem serviços em segundo plano", "DADOS FICTÍCIOS")
        }
    }

    static func sample(_ group: Group) -> ScanModel {
        let disk = DiskInfo(total: 512_000_000_000, free: 154_000_000_000, available: 181_500_000_000)
        let model = ScanModel(disk: disk)
        var report = QuickReport()
        let sizes: [(String, Int64)] = [
            ("Library/Caches/Google/Chrome", 5_800), (".npm/_cacache", 3_200),
            ("Library/Application Support/Code/CachedExtensionVSIXs", 1_750),
            ("Library/Caches/Homebrew", 920), ("Library/Caches/pip", 630)
        ]
        report.items[Group.cache.rawValue] = sizes.map { path, mb in
            let rule = Audit.caches.first { $0.path == path }!
            return Item(path: "~/" + path, bytes: mb * 1_000_000, title: rule.title, hint: rule.hint)
        }
        report.items[Group.image.rawValue] = [Item(path: "~/Downloads/Studio.dmg", bytes: 4_800_000_000)]
        let downloads: [(String, String, Int64)] = [
            ("City Walk", "mov", 1_200), ("Summer Prints", "zip", 680),
            ("Design System", "pdf", 360), ("Workshop", "key", 195), ("Field Notes", "zip", 65)
        ]
        report.items[Group.duplicate.rawValue] = downloads.map { name, ext, mb in
            let original = name + "." + ext
            return Item(path: "~/Downloads/\(name) (1).\(ext)", bytes: mb * 1_000_000,
                        hint: .named("audit.duplicate.keep", original), keeper: "~/Downloads/" + original)
        }
        report.items[Group.review.rawValue] = Audit.sensitive.prefix(3).map {
            Item(path: "~/" + $0.path, bytes: 800_000_000, title: $0.title, hint: $0.hint)
        }
        model.quick = report
        model.page = .group(group)
        model.status = tr("status.quickDone", "10:24")
        return model
    }

    @MainActor static func render(language: Language, group: Group, file: String) throws {
        Localization.language = language
        let dark = group == .duplicate
        let copy = captions(language)
        let headline = dark ? copy.duplicates : copy.cache
        let scene = VStack(spacing: 19) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(headline).font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.8)
                    Text(copy.privacy)
                        .font(.system(size: 16, weight: .medium)).foregroundStyle(.white.opacity(0.86))
                }
                Spacer()
                Text(copy.sample)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .tracking(1.5).foregroundStyle(Color(red: 0.61, green: 0.96, blue: 0.9))
            }.padding(.horizontal, 5).frame(height: 76)
            SpaceView(model: sample(group))
                .frame(width: 1080, height: 697)
                .background(Color(nsColor: .windowBackgroundColor))
                .overlay(alignment: .topLeading) {
                    HStack(spacing: 7) {
                        ForEach([Color.red, .yellow, .green], id: \.self) { color in
                            Circle().fill(color).frame(width: 11, height: 11)
                        }
                    }.padding(.leading, 16).padding(.top, 11)
                }
                .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 19).strokeBorder(.white.opacity(0.28), lineWidth: 1))
                .shadow(color: .black.opacity(0.27), radius: 14, y: 7)
        }
        .frame(width: 1080)
        .padding(.top, 24).padding(.bottom, 38).padding(.horizontal, 38)
        .background(LinearGradient(
            colors: dark ? [Color(red: 0.12, green: 0.12, blue: 0.31), .indigo, .teal]
                         : [Color(red: 0.04, green: 0.10, blue: 0.24), Color(red: 0.06, green: 0.26, blue: 0.53), .teal],
            startPoint: .topLeading, endPoint: .bottomTrailing))
        .environment(\.locale, Locale(identifier: language.rawValue))
        .environment(\.colorScheme, dark ? .dark : .light)
        .environment(\.displayScale, 2)
        let view = NSHostingView(rootView: scene)
        view.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        let bounds = NSRect(origin: .zero, size: view.fittingSize)
        let window = NSWindow(contentRect: bounds, styleMask: .borderless, backing: .buffered, defer: false)
        window.appearance = view.appearance
        window.contentView = view
        view.frame = bounds
        window.displayIfNeeded()
        view.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.18))
        view.layoutSubtreeIfNeeded()
        guard let bitmap = view.bitmapImageRepForCachingDisplay(in: bounds) else { throw CocoaError(.fileWriteUnknown) }
        view.cacheDisplay(in: bounds, to: bitmap)
        let destination = URL(fileURLWithPath: file)
        guard let image = bitmap.cgImage,
              let png = CGImageDestinationCreateWithURL(destination as CFURL, "public.png" as CFString, 1, nil)
        else { throw CocoaError(.fileWriteUnknown) }
        CGImageDestinationAddImage(png, image, nil)
        guard CGImageDestinationFinalize(png) else { throw CocoaError(.fileWriteUnknown) }
        print("Rendered \(file) (\(bitmap.pixelsWide) × \(bitmap.pixelsHigh))")
    }

    @MainActor static func main() throws {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.prohibited)
        NSApp.applicationIconImage = NSImage(contentsOfFile: "Resources/AppIcon.icns")
        let requested = CommandLine.arguments.dropFirst()
        for language in Language.supported where requested.isEmpty || requested.contains(language.rawValue) {
            let suffix = language == .simplified ? "zh" : language.rawValue
            try render(language: language, group: .cache, file: "docs/images/tidymeter-mac-cleaner-\(suffix).png")
            try render(language: language, group: .duplicate, file: "docs/images/tidymeter-duplicate-finder-\(suffix).png")
        }
    }
}
