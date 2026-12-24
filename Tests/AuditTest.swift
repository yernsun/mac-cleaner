import Foundation

@main enum AuditTest {
    static func main() throws {
        let fs = FileManager.default
        let root = fs.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let downloads = root.appendingPathComponent("Downloads")
        let npm = root.appendingPathComponent(".npm/_cacache")
        let backup = root.appendingPathComponent("Library/Application Support/Google/Chrome.backup.sample")
        for dir in [downloads, npm, backup] { try fs.createDirectory(at: dir, withIntermediateDirectories: true) }
        defer { try? fs.removeItem(at: root) }
        let sample = Data(repeating: 23, count: 1_100_011)
        let original = downloads.appendingPathComponent("样本.zip")
        let copy = downloads.appendingPathComponent("样本 (1).zip")
        try sample.write(to: copy)
        try sample.write(to: original)
        try sample.write(to: npm.appendingPathComponent("archive"))
        try sample.write(to: backup.appendingPathComponent("archive"))
        try Data(repeating: 11, count: sample.count).write(to: downloads.appendingPathComponent("different.zip"))
        try fs.createSymbolicLink(at: downloads.appendingPathComponent("alias.zip"), withDestinationURL: original)
        let hardlink = downloads.appendingPathComponent("linked.zip")
        try sample.write(to: hardlink)
        try fs.linkItem(at: hardlink, to: downloads.appendingPathComponent("another-link.zip"))
        let report = Audit.quick(base: root.path, cancelled: { false }, progress: { _ in })
        precondition(report[.duplicate].count == 1 && report[.duplicate][0].path == copy.path)
        precondition(report[.duplicate][0].keeper == original.path)
        precondition(report[.cache].count == 1 && report[.cache][0].path == npm.path)
        precondition(report[.review].count == 1 && report[.review][0].path == backup.path)
        precondition(report.priority == report[.cache].bytes + report[.duplicate].bytes)
        let tree = Audit.folder(root.path, cancelled: { false }, progress: { _ in })
        precondition(tree.total != nil && tree.issues.isEmpty && tree.folders.isEmpty && tree.files.isEmpty)
        let cancelled = Audit.quick(base: root.path, cancelled: { true }, progress: { _ in })
        precondition(cancelled.priority == 0)
        // The same in-memory results should be readable in another language,
        // including filenames from the user. No second disk scan is involved.
        Localization.language = .english
        let title = report[.cache][0].title
        precondition(title == tr("audit.rule.npm.title"))
        for language in Language.supported {
            Localization.language = language
            precondition(report[.cache][0].title == tr("audit.rule.npm.title"))
            if language != .english { precondition(report[.cache][0].title != title) }
            precondition(report[.duplicate][0].hint == tr("audit.duplicate.keep", "样本.zip"))
            let decoded = try JSONDecoder().decode(QuickReport.self, from: JSONEncoder().encode(report))
            precondition(decoded.priority == report.priority)
            precondition(decoded[.cache][0].title == report[.cache][0].title)
            precondition(decoded[.duplicate][0].hint == report[.duplicate][0].hint)
        }
        print("Audit tests passed")
    }
}
