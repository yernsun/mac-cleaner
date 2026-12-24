import Foundation
import Darwin

enum CLI {
    static func run(_ arguments: [String]) -> Int32 {
        let json = arguments.contains("--json")
        var args = arguments.filter { $0 != "--json" }
        if let index = args.firstIndex(of: "--lang") {
            guard index + 1 < args.count, let language = Language.argument(args[index + 1]) else {
                fputs(tr("cli.invalidLanguage", Language.options) + "\n", stderr)
                return 2
            }
            Localization.language = language
            args.removeSubrange(index...index + 1)
        }

        func printJSON<T: Encodable>(_ value: T) throws {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
            FileHandle.standardOutput.write(try encoder.encode(value))
            print()
        }
        func heading(_ path: String) {
            if let disk = DiskInfo.read(path) {
                print(tr("cli.space", volumeSize(disk.free), volumeSize(disk.total)))
                if let available = disk.available { print(tr("cli.available", volumeSize(available))) }
            }
        }
        func printRow(_ row: Item) {
            print(volumeSize(row.bytes), compactPath(row.path), row.incomplete ? tr("cli.partial") : "")
            if let keeper = row.keeper { print("    " + tr("audit.duplicate.keep", compactPath(keeper))) }
        }
        do {
            if args == ["--quick"] {
                let report = Audit.quick(cancelled: { false }, progress: { _ in })
                if json { try printJSON(report); return 0 }
                heading(home)
                print(tr("cli.priority", volumeSize(report.priority)))
                for group in Group.allCases {
                    print("\n" + tr("cli.group", group.title, report[group].count, volumeSize(report[group].bytes)))
                    report[group].forEach(printRow)
                }
                report.notes.forEach { print($0.wrappedValue) }
                if !report.issues.isEmpty { print(tr("cli.skipped", report.issues.count)) }
                return 0
            }
            if args.count == 2 && args[0] == "--scan" {
                let root = URL(fileURLWithPath: (args[1] as NSString).expandingTildeInPath, isDirectory: true)
                    .standardizedFileURL.resolvingSymlinksInPath().path
                var directory: ObjCBool = false
                guard !args[1].isEmpty, FileManager.default.fileExists(atPath: root, isDirectory: &directory), directory.boolValue else {
                    fputs(tr("cli.missing") + "\n", stderr)
                    return 1
                }
                let report = Audit.folder(root, cancelled: { false }, progress: { _ in })
                if json { try printJSON(report) }
                else {
                    heading(root)
                    print(tr("cli.total", compactPath(root), report.total.map(volumeSize) ?? tr("cli.unreadable")))
                    print(tr("cli.folders"))
                    report.folders.prefix(25).forEach(printRow)
                    print(tr("cli.files"))
                    report.files.prefix(25).forEach(printRow)
                    print(tr("cli.skipped", report.issues.count))
                }
                return report.total == nil ? 1 : 0
            }
            print(tr("cli.usage", Language.options))
            return args == ["--help"] ? 0 : 2
        } catch {
            fputs("\(error)\n", stderr)
            return 1
        }
    }
}
