import SwiftUI
import AppKit

struct TidyMeterApp: App {
    @StateObject private var model = ScanModel()

    var body: some Scene {
        let language = model.language
        Window(Text(Localization.string("view.name", language: language)), id: "storage") {
            SpaceView(model: model)
                .frame(minWidth: 980, minHeight: 660)
                .environment(\.locale, Locale(identifier: language.effective.rawValue))
        }
        .defaultSize(width: 1080, height: 730)
        .windowStyle(.hiddenTitleBar)
        .commands { CommandGroup(replacing: .newItem) {} }
    }
}

enum Page: Hashable {
    case group(Group)
    case folders, files, notes

    var title: String {
        switch self {
        case .group(let g): return g.title
        case .folders: return tr("page.folders")
        case .files: return tr("page.files")
        case .notes: return tr("page.notes")
        }
    }
    var icon: String {
        switch self {
        case .group(.cache): return "square.stack.3d.up"
        case .group(.image): return "opticaldisc"
        case .group(.duplicate): return "doc.on.doc"
        case .group(.review): return "exclamationmark.shield"
        case .folders: return "folder"
        case .files: return "doc.text"
        case .notes: return "info.circle"
        }
    }
    var color: Color {
        switch self {
        case .group(.image), .files: return .indigo
        case .group(.duplicate): return .teal
        case .group(.review): return .orange
        default: return .blue
        }
    }
    var detail: String {
        switch self {
        case .group(.cache): return tr("detail.cache")
        case .group(.image): return tr("detail.image")
        case .group(.duplicate): return tr("detail.duplicate")
        case .group(.review): return tr("detail.review")
        case .folders: return tr("detail.folders")
        case .files: return tr("detail.files")
        case .notes: return tr("detail.notes")
        }
    }
    var explorer: Bool { self == .folders || self == .files }
}

final class ScanModel: ObservableObject {
    @Published var page = Page.group(.cache) {
        didSet { if page != oldValue { query = "" } }
    }
    @Published private(set) var language = Localization.language
    @Published var query = ""
    @Published var quick: QuickReport?
    @Published var folder: FolderReport?
    @Published var current = ""
    @Published var status = tr("status.ready")
    @Published var busy = false
    @Published var disk: DiskInfo?
    @Published var scannedDisk: DiskInfo?
    @Published var notice: String?
    private var task: DispatchWorkItem?

    init(disk: DiskInfo? = DiskInfo.read(home)) {
        self.disk = disk
    }

    var issues: [String] { (quick?.issues ?? []) + (folder?.issues ?? []) }
    var folderSize: Int64? {
        guard let folder else { return nil }
        if page == .files || current == folder.root { return folder.total }
        return folder.folders.first { $0.path == current }?.bytes
    }
    var rows: [Item] {
        let raw: [Item]
        switch page {
        case .group(let group): raw = quick?[group] ?? []
        case .folders:
            guard let folder else { return [] }
            raw = (folder.folders + folder.files).filter {
                ($0.path as NSString).deletingLastPathComponent == current
            }.sorted(by: Item.largestFirst)
        case .files: raw = folder?.files ?? []
        case .notes: return []
        }
        if query.isEmpty { return raw }
        return raw.filter {
            $0.title.localizedCaseInsensitiveContains(query) || $0.path.localizedCaseInsensitiveContains(query) ||
                ($0.keeper?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }
    var failed: Bool { folder != nil && folder?.total == nil }

    func changeLanguage(_ language: Language) {
        guard !busy, language != Localization.language else { return }
        Localization.language = language
        self.language = language
        status = tr("status.ready")
    }

    func start(folderPath: String? = nil) {
        guard !busy else { return }
        busy = true
        status = folderPath != nil ? tr("status.folders") : tr("status.quick")
        let previous = page
        let signal = DispatchWorkItem {}
        task = signal
        DispatchQueue.global(qos: .utility).async {
            let progress: (String) -> Void = { text in
                DispatchQueue.main.async {
                    guard !signal.isCancelled else { return }
                    self.status = folderPath == nil ? text : tr("status.scanning", compactPath(text))
                }
            }
            let stop = { signal.isCancelled }
            let tree = folderPath.map { Audit.folder($0, cancelled: stop, progress: progress) }
            let summary = tree == nil ? Audit.quick(cancelled: stop, progress: progress) : nil
            let storage = DiskInfo.read(home)
            let selectedStorage = tree.flatMap { DiskInfo.read($0.root) }
            DispatchQueue.main.async {
                self.task = nil
                self.busy = false
                self.disk = storage
                if signal.isCancelled {
                    self.status = tr("status.stopped")
                    return
                }
                if let tree {
                    self.folder = tree
                    self.current = tree.root
                    self.scannedDisk = selectedStorage
                    if self.page == previous { self.page = .folders }
                } else if let summary {
                    self.quick = summary
                    if self.page == previous && previous.explorer { self.page = .group(.cache) }
                }
                self.query = ""
                let time = Date.now.formatted(.dateTime.hour().minute().locale(Locale(identifier: Localization.language.effective.rawValue)))
                self.status = tree == nil ? tr("status.quickDone", time) : tr("status.folderDone", time)
                if let tree, tree.total == nil { self.status = tr("status.unreadable", compactPath(tree.root)) }
            }
        }
    }
    func stop() { task?.cancel(); status = tr("status.stopping") }

    func chooseFolder() {
        let panel = NSOpenPanel()
        panel.title = tr("panel.folder")
        panel.prompt = tr("panel.scan")
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.directoryURL = URL(fileURLWithPath: home)
        if panel.runModal() == .OK, let url = panel.url {
            start(folderPath: url.standardizedFileURL.resolvingSymlinksInPath().path)
        }
    }

    func reveal(_ paths: [String]) {
        let urls = paths.filter { FileManager.default.fileExists(atPath: $0) }.map { URL(fileURLWithPath: $0) }
        if !urls.isEmpty { NSWorkspace.shared.activateFileViewerSelecting(urls) }
        if urls.count != paths.count { notice = tr("panel.missing") }
    }
    func copyPath(_ path: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(path, forType: .string)
    }
}
