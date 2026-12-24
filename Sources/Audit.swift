import Darwin
import Foundation

let home = FileManager.default.homeDirectoryForCurrentUser.path
func compactPath(_ path: String) -> String {
    if path == home { return "~" }
    return path.hasPrefix(home + "/") ? "~" + path.dropFirst(home.count) : path
}
func volumeSize(_ bytes: Int64) -> String {
    let size = Double(bytes)
    let locale = Locale(identifier: Localization.language.effective.rawValue)
    if bytes >= 1_000_000_000 { return String(format: "%.2f %@", locale: locale, size / 1e9, tr("unit.gb")) }
    if bytes >= 1_000_000 { return String(format: "%.1f %@", locale: locale, size / 1e6, tr("unit.mb")) }
    if bytes >= 1_000 { return String(format: "%.1f %@", locale: locale, size / 1e3, tr("unit.kb")) }
    return "\(bytes) " + tr("unit.byte")
}

struct DiskInfo: Codable {
    let total: Int64
    let free: Int64
    let available: Int64?
    var fraction: Double { total > 0 ? 1 - Double(free) / Double(total) : 0 }

    static func read(_ path: String) -> DiskInfo? {
        var disk = statfs()
        guard statfs(path, &disk) == 0, disk.f_blocks > 0 else { return nil }
        let free = Int64(disk.f_bavail) * Int64(disk.f_bsize)
        let total = Int64(disk.f_blocks) * Int64(disk.f_bsize)
        let values = try? URL(fileURLWithPath: path, isDirectory: true)
            .resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
        // Some processes and file systems return zero when estimates aren't available.
        let estimate = values?.volumeAvailableCapacityForImportantUsage ?? 0
        return DiskInfo(total: total, free: free, available: estimate > free && estimate <= total ? estimate : nil)
    }
}

enum Group: String, Codable, CaseIterable {
    case cache, image, duplicate, review

    var title: String {
        switch self {
        case .cache: return tr("audit.group.cache")
        case .image: return tr("audit.group.image")
        case .duplicate: return tr("audit.group.duplicate")
        case .review: return tr("audit.group.review")
        }
    }
}

struct Item: Identifiable, Codable {
    let path: String
    let bytes: Int64
    @ReportText var title: String
    @ReportText var hint: String
    var keeper: String? = nil
    var incomplete = false
    var id: String { path }

    init(path: String, bytes: Int64, title: ReportText? = nil, hint: ReportText = .literal(""), keeper: String? = nil, incomplete: Bool = false) {
        self.path = path
        self.bytes = bytes
        self._title = title ?? .literal((path as NSString).lastPathComponent)
        self._hint = hint
        self.keeper = keeper
        self.incomplete = incomplete
    }

    static func largestFirst(_ a: Item, _ b: Item) -> Bool {
        a.bytes == b.bytes ? a.path < b.path : a.bytes > b.bytes
    }
}

extension Array where Element == Item {
    var bytes: Int64 { reduce(0) { $0 + $1.bytes } }
}

struct QuickReport: Codable {
    var items = [String: [Item]]()
    var notes = [ReportText]()
    var issues = [String]()
    subscript(_ group: Group) -> [Item] { items[group.rawValue] ?? [] }
    var priority: Int64 { self[.cache].bytes + self[.image].bytes + self[.duplicate].bytes }
}

struct FolderReport: Codable {
    let root: String
    var total: Int64?
    var folders = [Item]()
    var files = [Item]()
    var issues = [String]()
}

enum Audit {
    typealias Rule = (path: String, title: ReportText, hint: ReportText)
    // These roots must not overlap. Keep private data and mutable updater
    // directories out of the priority subtotal.
    static let caches: [Rule] = [
        ("Library/Caches/Google/Chrome", .translated("audit.rule.chrome.title"), .translated("audit.rule.chrome.hint")),
        (".npm/_cacache", .translated("audit.rule.npm.title"), .translated("audit.rule.npm.hint")),
        ("Library/Application Support/Code/CachedExtensionVSIXs", .translated("audit.rule.vscode.title"), .translated("audit.rule.vscode.hint")),
        ("Library/Caches/pip", .translated("audit.rule.pip.title"), .translated("audit.rule.pip.hint")),
        (".cache/uv", .translated("audit.rule.uv.title"), .translated("audit.rule.uv.hint")),
        ("Library/Caches/Homebrew", .translated("audit.rule.homebrew.title"), .translated("audit.rule.homebrew.hint")),
        ("Library/Application Support/Google/GoogleUpdater/crx_cache", .translated("audit.rule.googleUpdater.title"), .translated("audit.rule.googleUpdater.hint")),
        ("Library/Developer/CoreSimulator/Caches/dyld", .translated("audit.rule.dyld.title"), .translated("audit.rule.dyld.hint")),
        ("Library/Caches/com.apple.dt.Xcode", .translated("audit.rule.xcode.title"), .translated("audit.rule.xcode.hint")),
        ("Library/Caches/Yarn", .translated("audit.rule.yarn.title"), .translated("audit.rule.yarn.hint"))
    ]
    static let sensitive: [Rule] = [
        (".com.futunn.FutuOpenD/Log", .translated("audit.rule.futu.title"), .translated("audit.rule.futu.hint")),
        ("Library/Containers/com.docker.docker/Data/vms", .translated("audit.rule.docker.title"), .translated("audit.rule.docker.hint")),
        ("Library/Application Support/com.apple.wallpaper/aerials/videos", .translated("audit.rule.wallpaper.title"), .translated("audit.rule.wallpaper.hint")),
        ("Library/Caches/com.tencent.xinWeChat/org.sparkle-project.Sparkle/Installation", .translated("audit.rule.wechat.title"), .translated("audit.rule.wechat.hint")),
        ("Library/Application Support/LarkShell/update", .translated("audit.rule.lark.title"), .translated("audit.rule.lark.hint")),
        (".diffusionbee/downloads", .translated("audit.rule.diffusionBee.title"), .translated("audit.rule.diffusionBee.hint")),
        (".ollama/models", .translated("audit.rule.ollama.title"), .translated("audit.rule.ollama.hint")),
        ("Library/Developer/Xcode/DerivedData", .translated("audit.rule.derivedData.title"), .translated("audit.rule.derivedData.hint"))
    ]

    static func quick(base: String = home, cancelled: () -> Bool, progress: (String) -> Void) -> QuickReport {
        var report = QuickReport()
        let downloads = DownloadAudit.scan(directory: base + "/Downloads", cancelled: cancelled, progress: progress)
        report.notes = downloads.notes
        report.items[Group.image.rawValue] = downloads.installers.map {
            Item(path: $0.path, bytes: $0.bytes, hint: .translated("audit.image.hint"))
        }
        report.items[Group.duplicate.rawValue] = downloads.duplicates.map {
            Item(path: $0.path, bytes: $0.bytes,
                 hint: .named("audit.duplicate.keep", (($0.keeper ?? "") as NSString).lastPathComponent),
                 keeper: $0.keeper)
        }

        let google = "Library/Application Support/Google"
        let names: [String]
        do { names = try FileManager.default.contentsOfDirectory(atPath: base + "/" + google) }
        catch {
            if (error as NSError).code != NSFileReadNoSuchFileError { report.issues.append(base + "/" + google) }
            names = []
        }
        let backups: [Rule] = names
            .filter { $0.hasPrefix("Chrome.backup.") }
            .map { (google + "/" + $0, .translated("audit.rule.chromeBackup.title"), .translated("audit.rule.chromeBackup.hint")) }
        for (group, rules) in [(Group.cache, caches), (.review, sensitive + backups)] {
            var rows = [Item]()
            for rule in rules {
                if cancelled() { return report }
                let path = base + "/" + rule.path
                var info = stat()
                guard lstat(path, &info) == 0 else {
                    if errno != ENOENT { report.issues.append(path) }
                    continue
                }
                guard info.st_mode & S_IFMT == S_IFDIR else { continue }
                progress(tr("audit.measuring", rule.title.wrappedValue))
                TreeWalk.scan(root: path, cancelled: cancelled, progress: { _ in }, issue: { report.issues.append($0) }) { e in
                    guard e.path == path, e.bytes > 0 else { return }
                    rows.append(Item(path: path, bytes: e.bytes, title: rule.title, hint: rule.hint, incomplete: e.incomplete))
                }
            }
            report.items[group.rawValue] = rows.sorted(by: Item.largestFirst)
        }
        return report
    }

    static func folder(_ root: String, cancelled: () -> Bool, progress: (String) -> Void) -> FolderReport {
        var result = FolderReport(root: root)
        TreeWalk.scan(root: root, cancelled: cancelled, progress: progress, issue: { result.issues.append($0) }) { entry in
            if entry.path == root {
                if !result.issues.contains(root) { result.total = entry.bytes }
            } else if entry.bytes >= 100_000_000 {
                let item = Item(path: entry.path, bytes: entry.bytes, incomplete: entry.incomplete)
                if entry.isDirectory { result.folders.append(item) } else { result.files.append(item) }
            }
        }
        result.folders.sort(by: Item.largestFirst)
        result.files.sort(by: Item.largestFirst)
        result.issues.sort()
        return result
    }
}
