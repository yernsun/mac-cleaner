import Foundation

@main enum TreeTest {
    static func main() throws {
        let fs = FileManager.default
        let root = fs.temporaryDirectory.appendingPathComponent(UUID().uuidString).path
        let child = root + "/测试 目录"
        let file = child + "/file"
        let alias = root + "/alias"
        try fs.createDirectory(atPath: child, withIntermediateDirectories: true)
        defer { try? fs.removeItem(atPath: root) }
        try Data(repeating: 42, count: 64_000).write(to: URL(fileURLWithPath: file))
        try fs.linkItem(atPath: file, toPath: child + "/hardlink")
        try fs.createSymbolicLink(atPath: alias, withDestinationPath: root)
        precondition(truncate(file, 300_000_000) == 0) // sparse file
        func allocated(_ path: String) -> Int64 {
            var info = stat()
            precondition(lstat(path, &info) == 0)
            return info.st_blocks * 512
        }
        var entries: [TreeEntry] = []
        var issues: [String] = []
        func scan(_ path: String, cancel: Bool = false) {
            entries = []
            issues = []
            TreeWalk.scan(root: path, cancelled: { cancel }, progress: { _ in },
                          issue: { issues.append($0) }, visit: { entries.append($0) })
        }
        scan(root)
        precondition(issues.isEmpty && entries.map(\.path) == [child, root])
        precondition(entries[0].bytes == allocated(child) + allocated(file))
        precondition(entries[1].bytes == entries[0].bytes + allocated(alias) + allocated(root))
        precondition(entries.allSatisfy { $0.isDirectory && !$0.incomplete })
        scan(root, cancel: true)
        precondition(issues.isEmpty && entries.isEmpty)
        scan(root + "/missing")
        precondition(issues == [root + "/missing"])
        if geteuid() != 0 {
            precondition(chmod(child, 0) == 0)
            defer { _ = chmod(child, 0o700) }
            scan(root)
            precondition(issues == [child] && entries.last?.incomplete == true)
        }
        print("TreeWalk tests passed")
    }
}
